class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.895.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.895.0/aos-darwin-arm64"
    sha256 "d190b1ba82569a1d25ba3037b876d897e15583b84042b7b3cf808b6c395482ef"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.895.0/aoscompose-darwin-arm64"
      sha256 "d190b1ba82569a1d25ba3037b876d897e15583b84042b7b3cf808b6c395482ef"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.895.0/aosguard-darwin-arm64"
      sha256 "0718176d637dcb00ee72edb407541652ec21e15f15a260f281553378b10e3752"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.895.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "0f5d8bdc0fbc795e96ce0c58aa58204ee6456175ef4cc625e8e7bbe69ffb1ba7"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.895.0/aos-linux-amd64"
      sha256 "bc34e10c440e82225f1c298c0c27745687eb0bf76df1479fa8e97698f537a419"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.895.0/aoscompose-linux-amd64"
        sha256 "bc34e10c440e82225f1c298c0c27745687eb0bf76df1479fa8e97698f537a419"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.895.0/aosguard-linux-amd64"
        sha256 "a2c6dfab805e56872267f6248f17fa0a9112766452e09d3ab99f87989546b81c"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.895.0/treehouse-linux-amd64"
        sha256 "8db3ed3f6578700d283a532d5080eeeabc229f7323c20511fa9c8d2979588ff6"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.895.0/aos-linux-arm64"
      sha256 "cec2f6595cc5268581f7690a529e2e7d738f7246937301fbe5bedfbb501b197c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.895.0/aoscompose-linux-arm64"
        sha256 "cec2f6595cc5268581f7690a529e2e7d738f7246937301fbe5bedfbb501b197c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.895.0/aosguard-linux-arm64"
        sha256 "ece6b7fcc1ec5f1e2e22e803446221bddbe17bbc9363925e1e907094ab704ea2"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.895.0/treehouse-linux-arm64"
        sha256 "d70bed67c4c494ae6d53687aceb0671e5c1e7241ee54d33d3841602358feda1b"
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
