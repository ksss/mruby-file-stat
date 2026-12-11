mruby_version = ENV["MRUBY_VERSION"] || 'master'
mruby_dir = "mruby-#{mruby_version}"

file 'mruby-head' do
  sh "git clone --depth 1 --no-single-branch https://github.com/mruby/mruby.git"
  sh "mv mruby mruby-head"
end

file mruby_dir => 'mruby-head' do
  sh "cp -a mruby-head #{mruby_dir}"
  cd mruby_dir do
    sh "git checkout #{mruby_version}"
  end
end

file "#{mruby_dir}/ci_build_config.rb" => [mruby_dir, ".ci_build_config.rb"] do
  sh "cp #{File.expand_path(".ci_build_config.rb")} #{mruby_dir}/ci_build_config.rb"
end

# mingw-w64 14.0+ declares mkdtemp() in stdlib.h, which conflicts with the
# static mkdtemp() in mruby-io's test of mruby <= 4.1.1. Backport the guard
# from mruby master. Does nothing once the file already has a guard.
task :patch_mruby_io_test => mruby_dir do
  path = "#{mruby_dir}/mrbgems/mruby-io/test/mruby_io_test.c"
  src = File.read(path)
  unless src.include?("mkdtemp() since 14.0")
    patched = src.sub(/^static char\*\s*\r?\nmkdtemp\(char \*temp\)\r?\n\{.*?^\}\r?\n/m) do |func|
      "/* mingw-w64 has mkdtemp() since 14.0 */\n" \
      "#if !defined(__MINGW64_VERSION_MAJOR) || __MINGW64_VERSION_MAJOR < 14\n" \
      "#{func}#endif\n"
    end
    File.write(path, patched) unless patched == src
  end
end

desc "run test with mruby"
task :test => ["#{mruby_dir}/ci_build_config.rb", :patch_mruby_io_test] do
  cd mruby_dir do
    sh "rake -E 'STDOUT.sync=true' test all MRUBY_CONFIG=ci_build_config.rb"
  end
end
