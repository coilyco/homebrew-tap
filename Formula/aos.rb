class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.860.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.860.0/aos-darwin-arm64"
    sha256 "203ea4f25956236a6b070878f3edeac3c6f9a387272b75396e8aa6373bb57403"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.860.0/aoscompose-darwin-arm64"
      sha256 "203ea4f25956236a6b070878f3edeac3c6f9a387272b75396e8aa6373bb57403"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.860.0/aosguard-darwin-arm64"
      sha256 "f166070f49c2f5a895e24ad8a73237fb8e05dab37d0adb050f6f36d1e82e7ba1"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.860.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "138d721d27d96d32e71bcee16708eade80839229c04366c5a2055bec5b83d7ae"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.860.0/aos-linux-amd64"
      sha256 "f03fe2255115d6f0a43f2f07f357a58ee719ffd4527ea244a3942c17ce046cba"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.860.0/aoscompose-linux-amd64"
        sha256 "f03fe2255115d6f0a43f2f07f357a58ee719ffd4527ea244a3942c17ce046cba"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.860.0/aosguard-linux-amd64"
        sha256 "2bccabb851293abe715cb9bc6ec3ea89af8dcdc09c024940439ffbb6e57094fc"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.860.0/treehouse-linux-amd64"
        sha256 "280b2c5d539f3c26283bae611ce0f1531d5fd4c2e36dfb5fea481455c3e2f7ba"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.860.0/aos-linux-arm64"
      sha256 "7a386e7252af5b6161c7547382128ebc6b32af7a2eb22829d29610d02c9e7c97"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.860.0/aoscompose-linux-arm64"
        sha256 "7a386e7252af5b6161c7547382128ebc6b32af7a2eb22829d29610d02c9e7c97"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.860.0/aosguard-linux-arm64"
        sha256 "8ed6ea78c7b708c6212ce89a42c8863704468388a2c0f0d47c140948cc08c5aa"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.860.0/treehouse-linux-arm64"
        sha256 "022f5dd9f5d9a8582224fb8900f56e3cc3271b8fde8b13090713cc735cf4d5f4"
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
