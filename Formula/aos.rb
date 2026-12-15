class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.923.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.923.0/aos-darwin-arm64"
    sha256 "4e63d3a393f1d94e0af541ac7aecf806c034f959900385bb32e9c1127e691718"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.923.0/aoscompose-darwin-arm64"
      sha256 "4e63d3a393f1d94e0af541ac7aecf806c034f959900385bb32e9c1127e691718"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.923.0/aosguard-darwin-arm64"
      sha256 "1f59c38ac98ffd57aa33678ec312d24c6fa371e71275717af50cc73533aa3960"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.923.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "552c500c29463f060237b5c647325198e5e7e5267f0ad8332e3c04c9990ecf8c"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.923.0/aos-linux-amd64"
      sha256 "e9536a6d480d1c09cde659518bc60effac14350f8b182a823a8cb69b66e65971"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.923.0/aoscompose-linux-amd64"
        sha256 "e9536a6d480d1c09cde659518bc60effac14350f8b182a823a8cb69b66e65971"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.923.0/aosguard-linux-amd64"
        sha256 "1dfcb979e572a1b474189353b7b9a520abc2e200a2aed526e823fe522351cc2f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.923.0/treehouse-linux-amd64"
        sha256 "6218ece24266ffde483d84f25b1afe93cd4c8a467bd459043f87417edb64aa26"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.923.0/aos-linux-arm64"
      sha256 "201a89e0de36c01e67bf0c4fc3c9192f125bd70d404633c54435088edbc8b0a5"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.923.0/aoscompose-linux-arm64"
        sha256 "201a89e0de36c01e67bf0c4fc3c9192f125bd70d404633c54435088edbc8b0a5"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.923.0/aosguard-linux-arm64"
        sha256 "14b515061496a35ce0e0d9d61d176b04943139764e88091d85b7a97bc4a665ff"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.923.0/treehouse-linux-arm64"
        sha256 "86d66c717a8b68b3e65f6843ce02f6d5245eb802239f6b2ec08f069ca48f0ff2"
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
