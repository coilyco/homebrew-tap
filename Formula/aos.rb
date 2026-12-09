class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.815.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.815.0/aos-darwin-arm64"
    sha256 "0af5ffd26ea9e844de24e7e53e5315535be7208a47036bf4201c662670d3af3c"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.815.0/aoscompose-darwin-arm64"
      sha256 "0af5ffd26ea9e844de24e7e53e5315535be7208a47036bf4201c662670d3af3c"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.815.0/aosguard-darwin-arm64"
      sha256 "33e1fd5443b337c419c27b3702ddd311ca6e2a17ec1b8375c025ee63ae20e3ae"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.815.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "01c0ab74e52eab6ae6bccacf304bd8ff49d78746dd8403411e06626a23021bbd"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.815.0/aos-linux-amd64"
      sha256 "2831f1126f96f020c4f73d08c7d2d4c85d4bc976bc6a11187adc8204bdb9db31"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.815.0/aoscompose-linux-amd64"
        sha256 "2831f1126f96f020c4f73d08c7d2d4c85d4bc976bc6a11187adc8204bdb9db31"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.815.0/aosguard-linux-amd64"
        sha256 "b004cce13137ab7c8f9995c57e718b2144f6085381e66988b767e785b8183618"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.815.0/treehouse-linux-amd64"
        sha256 "2bce121c9985401d5a8e0327cf7adb63b26cf5789e7137b7224f358738a58a6c"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.815.0/aos-linux-arm64"
      sha256 "a3557d008f25c2362d575f6cda0784434dc0ba527ccb5cc61d733181cc9e1de1"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.815.0/aoscompose-linux-arm64"
        sha256 "a3557d008f25c2362d575f6cda0784434dc0ba527ccb5cc61d733181cc9e1de1"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.815.0/aosguard-linux-arm64"
        sha256 "c214ca9061e54975db8da468226afba51b63e4a2b5298b2c7b37e6c2858c6369"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.815.0/treehouse-linux-arm64"
        sha256 "fac001b2229ef6049c9955c05950391b8a470879e68a6ff2fbe42875176e7d44"
      end
    end
  end

  def install
    bin.install Dir["aos-*"].first => "aos"
    resource("aoscompose").stage { bin.install Dir["aoscompose-*"].first => "aoscompose" }
    bin.install_symlink bin/"aoscompose" => "aoscomposed"
    resource("aosguard").stage { bin.install Dir["aosguard-*"].first => "aosguard" }
    # macOS installs the signed bundle, whole (:nounzip) because a stage would
    # step into it, and links bin/treehouse to its executable. See docs/aos-cli.md.
    if OS.mac?
      resource("treehouse").stage do
        system "tar", "-xzf", Dir["*.tar.gz"].first, "-C", prefix
      end
      bin.install_symlink prefix/"Treehouse.app/Contents/MacOS/treehouse"
    else
      resource("treehouse").stage { bin.install Dir["treehouse-*"].first => "treehouse" }
    end
    # aterm is the old name, kept for one release window (COI-3950).
    bin.install_symlink bin/"treehouse" => "aterm"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/treehouse --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
