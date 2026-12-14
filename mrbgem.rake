MRuby::Gem::Specification.new('mruby-file-stat') do |spec|
  spec.license = 'MIT'
  spec.author  = 'ksss <co000ri@gmail.com>'
  # Time.at is all this takes from mruby-time, by name at run time. A gem
  # configured before this one that conflicts with mruby-time brings its
  # own Time (PicoRuby's picoruby-time), so only then is mruby-time left out.
  unless build.gems.any? { |g| g.conflicts.any? { |c| c[:gem] == 'mruby-time' } }
    spec.add_dependency('mruby-time')
  end
  spec.add_test_dependency('mruby-io')
end
