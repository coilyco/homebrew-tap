class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.900.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.900.0/aos-darwin-arm64"
    sha256 "56234b9ed033ec300634ecf7b8e8300b41bed81aec1d18d9df18a39576a8ad5e"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.900.0/aoscompose-darwin-arm64"
      sha256 "56234b9ed033ec300634ecf7b8e8300b41bed81aec1d18d9df18a39576a8ad5e"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.900.0/aosguard-darwin-arm64"
      sha256 "31ed90e93c647aeb5ac41e289c2aac3354c467c42638c84d58c28e1cd18d201a"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.900.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "c9afa6ce2c27196799124db0d324f743f6178df20b08d3dd729dfd12f3929ef4"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.900.0/aos-linux-amd64"
      sha256 "73a248ee11e6d818f95232ac7dfad80c07f6fb3c71161170892b1b876d931961"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.900.0/aoscompose-linux-amd64"
        sha256 "73a248ee11e6d818f95232ac7dfad80c07f6fb3c71161170892b1b876d931961"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.900.0/aosguard-linux-amd64"
        sha256 "be1cb11a6b0a96c1e58b91ebd0e670c504114ef0dcd5789e3b0575e20f520278"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.900.0/treehouse-linux-amd64"
        sha256 "ae493683d168b6b6f50a55f263c1946b85a6df9579a2626298b0c2b0665aa4b4"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.900.0/aos-linux-arm64"
      sha256 "bb6aee5b8c5f496bf2f12a1bf63c7365927f049416bb27f21226acceaa9b9d60"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.900.0/aoscompose-linux-arm64"
        sha256 "bb6aee5b8c5f496bf2f12a1bf63c7365927f049416bb27f21226acceaa9b9d60"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.900.0/aosguard-linux-arm64"
        sha256 "3e5ec05dea949c33a905f2535c8196575eb3aa80afe53e5003faa775c9688bbc"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.900.0/treehouse-linux-arm64"
        sha256 "de101a197c64fabdf91955f719fcd5dda892ea7b7c16c9ee5f757b750d992fb9"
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
