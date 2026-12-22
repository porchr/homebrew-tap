# porchr (코어·CLI), porchr-ui (UI 클라이언트·그리는 엔진), 기본 플러그인 porchr-nvim, 화면 묶음 porchr-code를 formula 하나로 같이 깐다.
# install/package.sh가 이 틀로 porchr.rb를 만든다. 하나로 둔 까닭: Homebrew 6부터 다른 사람의 tap은 이름을 대고 깐 formula만 믿어서,
# 같은 tap의 formula에 기대면 `brew install porchr/tap/porchr` 한 줄로 깔리지 않는다.
# porchr-nvim·porchr-code는 <prefix>/share/porchr/plugins/<이름>에 깔린다. porchr-ui는 실행 파일 옆 ../share/porchr/plugins에서도 찾는다.
# brew upgrade는 도는 코어를 건드리지 않는다. brew uninstall은 기록과 설정을 남긴다
class Porchr < Formula
  desc "Run coding agent CLIs apart from their UI"
  homepage "https://github.com/porchr/porchr"
  version "0.1.1"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/porchr/porchr/releases/download/v0.1.1/porchr-0.1.1-aarch64-apple-darwin.tar.gz"
      sha256 "d5a09e52052b2c4eb9b4b686f1927e611fee0c2e12d5616c4eebea00a710bfae"

      resource "porchr-ui" do
        url "https://github.com/porchr/porchr/releases/download/v0.1.1/porchr-ui-0.1.1-aarch64-apple-darwin.tar.gz"
        sha256 "75714809ecb7891d4e74042ba9693d5e2bfbf15810efaac278401636e93afedb"
      end
    end
    on_intel do
      url "https://github.com/porchr/porchr/releases/download/v0.1.1/porchr-0.1.1-x86_64-apple-darwin.tar.gz"
      sha256 "b8e976deccd27ae0e4eda9ab3ff1f21f4b566c56da9c8e7a96fb0dbbd71db8cd"

      resource "porchr-ui" do
        url "https://github.com/porchr/porchr/releases/download/v0.1.1/porchr-ui-0.1.1-x86_64-apple-darwin.tar.gz"
        sha256 "c7617d40ba55bc1d812d9fbde773cb2a9dd7d25a16a5fb0a6912f6e258848406"
      end
    end
  end

  resource "porchr-nvim" do
    url "https://github.com/porchr/porchr/releases/download/v0.1.1/porchr-nvim-0.1.0.tar.gz"
    sha256 "250282926cd585afde93fe072499f2a83ac39efa8b063cdee90964191f4a1b1a"
  end

  resource "porchr-code" do
    url "https://github.com/porchr/porchr/releases/download/v0.1.1/porchr-code-0.1.1.tar.gz"
    sha256 "5345a869eed0b3f08a7724b55966c669b099818c7b8b7a76c2b8259f3a8a3342"
  end

  def install
    bin.install "bin/porchr"
    resource("porchr-ui").stage { bin.install "bin/porchr-ui" }
    resource("porchr-nvim").stage { (share/"porchr/plugins/porchr-nvim").install Dir["*"] }
    resource("porchr-code").stage { (share/"porchr/plugins/porchr-code").install Dir["*"] }
  end

  # brew가 그대로 보이는 글이라 설정 파일의 lang을 따르지 못한다: 영어 하나 (brew 자신의 글도 영어다)
  def caveats
    <<~EOS
      porchr uses an installed Claude Code (claude). If it's missing, install it from https://claude.com/claude-code and log in.
      Start: porchr ui (the first time, it asks which controls to use (nvim-like or Claude Code-like) and which permission mode new sessions use)
      For Korean, put lang = "ko" at the top of ~/.config/porchr/config.toml.

      brew upgrade leaves a running core alone. The new core starts with the next porchr ui after porchr stop (when no turn is running).
      brew uninstall keeps history (~/.local/state/porchr) and settings (~/.config/porchr).
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/porchr --version")
    assert_match "0.1.1", shell_output("#{bin}/porchr-ui --version")
    assert_path_exists share/"porchr/plugins/porchr-nvim/porchr-plugin.toml"
    assert_path_exists share/"porchr/plugins/porchr-code/porchr-bundle.toml"
  end
end
