# Github-style avatars generator
Simple script, which generates GitHub's avatar-style images.

It uses GitHub's own identicon algorithm, so a GitHub user ID passed as the seed gives exactly that user's identicon.

Example:

![](https://raw.githubusercontent.com/Volosh1n/github-avatar-generator/master/examples/image.png)

## [Other examples](https://github.com/Volosh1n/github-avatar-generator/tree/master/examples)

## Setup

```sh
bundle install
```

## Usage

Generate a random avatar into `avatar.png`:

```sh
bundle exec ruby index.rb
```

Or use the class directly:

```ruby
require_relative 'github_avatar'

GithubAvatar.create.save('random.png')
GithubAvatar.create(seed: 'any string').save('always_the_same.png')
GithubAvatar.create(seed: 583231).save('octocat.png')
GithubAvatar.create(seed: 'any string', width: 200, height: 100).save('wide.png')
```

Options:

- `seed:` — any value, converted to a string. The same seed always gives the same image. Without it, the image is random. A GitHub user ID (for example, `583231` for `octocat`) gives the same image as `https://github.com/identicons/<login>.png`.
- `width:`, `height:` — image size in pixels, integers of at least 6, `420` by default. Cells stay square: on a non-square image the figure is centered.

## Development

```sh
bundle exec rspec
bundle exec rubocop
```
