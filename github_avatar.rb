# frozen_string_literal: true

require 'chunky_png'
require 'digest'
require 'securerandom'

class GithubAvatar
  GRID_SIZE = 5
  HALF_GRID_SIZE = (GRID_SIZE + 1) / 2
  MIN_SIDE = GRID_SIZE + 1
  BACKGROUND_COLOR = ChunkyPNG::Color.rgb(240, 240, 240)

  def self.create(...)
    new(...).call
  end

  attr_reader :seed, :height, :width

  def initialize(seed: SecureRandom.hex, height: 420, width: 420)
    validate_side!(:height, height)
    validate_side!(:width, width)

    @seed = seed.to_s
    @height = height
    @width = width
  end

  def call
    png = ChunkyPNG::Image.new(width, height, BACKGROUND_COLOR)
    grid.each_with_index do |row, row_index|
      row.each_with_index do |filled, column_index|
        draw_cell(png, row_index, column_index) if filled
      end
    end
    png
  end

  private

  def validate_side!(name, value)
    return if value.is_a?(Integer) && value >= MIN_SIDE

    raise ArgumentError, "#{name} must be an Integer >= #{MIN_SIDE}, got #{value.inspect}"
  end

  def digest
    @digest ||= Digest::MD5.hexdigest(seed)
  end

  def grid
    @grid ||= Array.new(GRID_SIZE) do |row|
      left_half = Array.new(HALF_GRID_SIZE) do |column|
        digest[((HALF_GRID_SIZE - 1 - column) * GRID_SIZE) + row].to_i(16).even?
      end
      left_half + left_half.first(GRID_SIZE - HALF_GRID_SIZE).reverse
    end
  end

  def figure_color
    @figure_color ||= begin
      hue = digest[25, 3].to_i(16) * 360.0 / 0xfff
      saturation = (65 - (digest[28, 2].to_i(16) * 20.0 / 0xff)) / 100
      lightness = (75 - (digest[30, 2].to_i(16) * 20.0 / 0xff)) / 100
      ChunkyPNG::Color.rgb(*hsl_to_rgb(hue, saturation, lightness))
    end
  end

  def hsl_to_rgb(hue, saturation, lightness)
    chroma = (1 - ((2 * lightness) - 1).abs) * saturation
    x = chroma * (1 - (((hue / 60) % 2) - 1).abs)
    rgb = case hue
          when 0...60 then [chroma, x, 0]
          when 60...120 then [x, chroma, 0]
          when 120...180 then [0, chroma, x]
          when 180...240 then [0, x, chroma]
          when 240...300 then [x, 0, chroma]
          else [chroma, 0, x]
          end
    rgb.map { |channel| ((channel + lightness - (chroma / 2)) * 255).round }
  end

  def cell_size
    @cell_size ||= [width, height].min / MIN_SIDE
  end

  def offset_x
    (width - (cell_size * GRID_SIZE)) / 2
  end

  def offset_y
    (height - (cell_size * GRID_SIZE)) / 2
  end

  def draw_cell(png, row, column)
    x0 = offset_x + (column * cell_size)
    y0 = offset_y + (row * cell_size)
    png.rect(x0, y0, x0 + cell_size, y0 + cell_size, figure_color, figure_color)
  end
end
