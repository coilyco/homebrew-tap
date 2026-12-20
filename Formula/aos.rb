class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1012.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1012.0/aos-darwin-arm64"
    sha256 "c5cfe15f1d8d32aff69f235e975febff89620689b2797f93ed8550c304f9e654"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1012.0/aoscompose-darwin-arm64"
      sha256 "c5cfe15f1d8d32aff69f235e975febff89620689b2797f93ed8550c304f9e654"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1012.0/aosguard-darwin-arm64"
      sha256 "4bbb5214a0a5447479573e24f48f5a492c95c6eab6a730a5df065ed0f2c6b1c0"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1012.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "bf8f7617ae17471910bfb84b41a478ceb6ed1c991fead83fccdeb532ab0c7b3c"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1012.0/aos-linux-amd64"
      sha256 "cc73be72bbaea0d8b863a5bb77bc68bcf77543a26a5754966909fd6ddb15637a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1012.0/aoscompose-linux-amd64"
        sha256 "cc73be72bbaea0d8b863a5bb77bc68bcf77543a26a5754966909fd6ddb15637a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1012.0/aosguard-linux-amd64"
        sha256 "042f5382186f93682ed84982218e3b91d36ef735adbc85f7ab4e1e00ac67a75c"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1012.0/treehouse-linux-amd64"
        sha256 "263d8087cf81967c9a00c67e905c508d681871301575bc15159e4802ae494dff"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1012.0/aos-linux-arm64"
      sha256 "4ba584bbd9e9778862c0955532f2189bf9247652c62fcf576cb9d3f2a28abed6"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1012.0/aoscompose-linux-arm64"
        sha256 "4ba584bbd9e9778862c0955532f2189bf9247652c62fcf576cb9d3f2a28abed6"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1012.0/aosguard-linux-arm64"
        sha256 "00a978969ec82f55e13ae56d3f793e8af6df851f3dbea6d1c8799d2c707601ab"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1012.0/treehouse-linux-arm64"
        sha256 "32148002e592cf7c7d59aa99ca90edbabe9c218096f7d0a83f055bedb4d21ac1"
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
