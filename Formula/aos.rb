class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1036.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1036.0/aos-darwin-arm64"
    sha256 "b3b48300d082f15f97c01f532a68cf5aaa957a75762e9057d1d3887ac1331725"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1036.0/aoscompose-darwin-arm64"
      sha256 "b3b48300d082f15f97c01f532a68cf5aaa957a75762e9057d1d3887ac1331725"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1036.0/aosguard-darwin-arm64"
      sha256 "995c2c7d88023e71da46f08dcf8f03cd97bbdf9e92f18596cdd1749715f7d0ad"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1036.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "5342beb33ae1848f668ca11f7e612c8479856c470e7fe083958315bd2455ada2"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1036.0/aos-linux-amd64"
      sha256 "5515527ec9763b78d642d4163b1e413f86323867ad4adecace9ff7f67fa3175d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1036.0/aoscompose-linux-amd64"
        sha256 "5515527ec9763b78d642d4163b1e413f86323867ad4adecace9ff7f67fa3175d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1036.0/aosguard-linux-amd64"
        sha256 "998f8fcb34ddcabc80d64e8a168be7ba46f625c645759404acf789c7fc3ed769"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1036.0/treehouse-linux-amd64"
        sha256 "826b96dbf583aef7bbad55240e35f9d0cb816b58d29e54eee43d7712c427dcd1"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1036.0/aos-linux-arm64"
      sha256 "a014947426117103acfa43e7ad7ddf7d40720348dbe8aff56ecfa5601949b5c5"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1036.0/aoscompose-linux-arm64"
        sha256 "a014947426117103acfa43e7ad7ddf7d40720348dbe8aff56ecfa5601949b5c5"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1036.0/aosguard-linux-arm64"
        sha256 "ea9fe263a335ddcecfd975ab982fc3df585ede9deec89549cb9c5a644e69a5e3"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1036.0/treehouse-linux-arm64"
        sha256 "78d4422a6c6fe4e683b4195c33326fb11110f41a18f616c93a72aff314c60fb3"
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
