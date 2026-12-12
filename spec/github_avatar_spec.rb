# frozen_string_literal: true

RSpec.describe GithubAvatar do
  describe '.create' do
    it 'matches the GitHub identicon of the user with the given ID' do
      octocat = ChunkyPNG::Image.from_file(File.join(__dir__, 'fixtures', 'octocat.png'))

      expect(described_class.create(seed: 583_231)).to eq(octocat)
    end

    it 'returns the same image for the same seed' do
      first_image = described_class.create(seed: 'seed')

      expect(described_class.create(seed: 'seed')).to eq(first_image)
    end

    it 'returns different images for different seeds' do
      expect(described_class.create(seed: 'seed')).not_to eq(described_class.create(seed: 'another seed'))
    end

    it 'treats an integer seed as its string form' do
      expect(described_class.create(seed: 1)).to eq(described_class.create(seed: '1'))
    end

    it 'is 420x420 by default' do
      image = described_class.create

      expect([image.width, image.height]).to eq([420, 420])
    end

    it 'uses the given width and height' do
      image = described_class.create(seed: 'seed', width: 200, height: 100)

      expect([image.width, image.height]).to eq([200, 100])
    end

    it 'draws the figure in one color on the background' do
      colors = described_class.create(seed: 'seed').pixels.uniq

      expect(colors).to contain_exactly(described_class::BACKGROUND_COLOR, an_instance_of(Integer))
    end

    it 'mirrors the figure left to right' do
      image = described_class.create(seed: 'seed')
      cell_centers = Array.new(5) { |index| 70 + (index * 70) }
      rows = cell_centers.map { |y| cell_centers.map { |x| image[x, y] } }

      expect(rows.map(&:reverse)).to eq(rows)
    end

    it 'centers the square figure on a wide image' do
      wide = described_class.create(seed: 'seed', width: 200, height: 100)

      expect(wide.crop(50, 0, 100, 100)).to eq(described_class.create(seed: 'seed', width: 100, height: 100))
    end

    it 'centers the square figure on a tall image' do
      tall = described_class.create(seed: 'seed', width: 100, height: 200)

      expect(tall.crop(0, 50, 100, 100)).to eq(described_class.create(seed: 'seed', width: 100, height: 100))
    end
  end

  describe '.new' do
    it 'uses a random seed when none is given' do
      allow(SecureRandom).to receive(:hex).and_return('random')

      expect(described_class.new.seed).to eq('random')
    end

    it 'accepts the smallest size' do
      expect { described_class.new(width: 6, height: 6) }.not_to raise_error
    end

    [0, 5, 10.5, '100', nil].each do |side|
      it "rejects width #{side.inspect}" do
        expect { described_class.new(width: side) }.to raise_error(ArgumentError, /width/)
      end

      it "rejects height #{side.inspect}" do
        expect { described_class.new(height: side) }.to raise_error(ArgumentError, /height/)
      end
    end
  end
end
