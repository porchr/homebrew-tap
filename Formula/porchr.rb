# porchr (코어·CLI), porchr-ui (UI 클라이언트·그리는 엔진), 기본 플러그인 porchr-nvim, 화면 묶음 porchr-code를 formula 하나로 같이 깐다.
# install/package.sh가 이 틀로 porchr.rb를 만든다. 하나로 둔 까닭: Homebrew 6부터 다른 사람의 tap은 이름을 대고 깐 formula만 믿어서,
# 같은 tap의 formula에 기대면 `brew install porchr/tap/porchr` 한 줄로 깔리지 않는다.
# porchr-nvim·porchr-code는 <prefix>/share/porchr/plugins/<이름>에 깔린다. porchr-ui는 실행 파일 옆 ../share/porchr/plugins에서도 찾는다.
# brew upgrade는 도는 코어를 건드리지 않는다. brew uninstall은 기록과 설정을 남긴다
class Porchr < Formula
  desc "Run coding agent CLIs apart from their UI"
  homepage "https://github.com/porchr/porchr"
  version "0.1.0"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/porchr/porchr/releases/download/v0.1.0/porchr-0.1.0-aarch64-apple-darwin.tar.gz"
      sha256 "3aa7b9d0d3723e6741f3cd699bc53130cb29fe6f3c971ee80fa4e0c1a4d57553"

      resource "porchr-ui" do
        url "https://github.com/porchr/porchr/releases/download/v0.1.0/porchr-ui-0.1.0-aarch64-apple-darwin.tar.gz"
        sha256 "2422d7a40126e59b01de0d9301c75b81a38e9ea506f58d02e5209748941c0c7a"
      end
    end
    on_intel do
      url "https://github.com/porchr/porchr/releases/download/v0.1.0/porchr-0.1.0-x86_64-apple-darwin.tar.gz"
      sha256 "60aaece7791c939dc2d162cd9ecb49a85863215d9adb4ff9ddf3c03be2ea772c"

      resource "porchr-ui" do
        url "https://github.com/porchr/porchr/releases/download/v0.1.0/porchr-ui-0.1.0-x86_64-apple-darwin.tar.gz"
        sha256 "c70b66839cd169f0eedd5f9ba23ff604d950de628126612bb0ec1b9a3dcec761"
      end
    end
  end

  resource "porchr-nvim" do
    url "https://github.com/porchr/porchr/releases/download/v0.1.0/porchr-nvim-0.1.0.tar.gz"
    sha256 "0333eff7bbb224afa4b70fc15d01e6e6a416d3f67e3da0576e95ae3bfc98019b"
  end

  resource "porchr-code" do
    url "https://github.com/porchr/porchr/releases/download/v0.1.0/porchr-code-0.1.0.tar.gz"
    sha256 "f4fbe20c42c247682f7b6cb4065574c3db1701b0724bf89d415da38040efc890"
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
    assert_match "0.1.0", shell_output("#{bin}/porchr-ui --version")
    assert_path_exists share/"porchr/plugins/porchr-nvim/porchr-plugin.toml"
    assert_path_exists share/"porchr/plugins/porchr-code/porchr-bundle.toml"
  end
end
