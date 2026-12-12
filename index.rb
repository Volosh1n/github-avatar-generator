# frozen_string_literal: true

require_relative 'github_avatar'

GithubAvatar.create.save(File.join(__dir__, 'avatar.png'))
