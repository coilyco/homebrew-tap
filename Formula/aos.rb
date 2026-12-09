class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.796.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.796.0/aos-darwin-arm64"
    sha256 "54dceb4e85bc323ae63bde0328641f96656df2b28c8f3bba2ac5e9e9660c7c43"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.796.0/aoscompose-darwin-arm64"
      sha256 "54dceb4e85bc323ae63bde0328641f96656df2b28c8f3bba2ac5e9e9660c7c43"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.796.0/aosguard-darwin-arm64"
      sha256 "0783822b6bb52540f289a252187ddf92a7f3435d89e80301e2ad00f094f7c46b"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.796.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "927b38d2c2d5ec7e267a42a0cd4b61c0e78f48d189ed22a813d4b280efd58cf5"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.796.0/aos-linux-amd64"
      sha256 "1d7d9702b78693cba945a8b46a0a00d4a0a7a6d03ae6de29cdb67dc965a58e8c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.796.0/aoscompose-linux-amd64"
        sha256 "1d7d9702b78693cba945a8b46a0a00d4a0a7a6d03ae6de29cdb67dc965a58e8c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.796.0/aosguard-linux-amd64"
        sha256 "1d582333dba1582ff8bba14a9a96a003979d51e1c859f01c61d2c521738eb383"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.796.0/treehouse-linux-amd64"
        sha256 "ef9125467803fc71a94511537b9f8fe005cdf305c0d9c3807402daadf7a0af67"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.796.0/aos-linux-arm64"
      sha256 "8faa009aa74ec803561479a45820bba6aa2f4c9beebc3ee041c2e868c256670d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.796.0/aoscompose-linux-arm64"
        sha256 "8faa009aa74ec803561479a45820bba6aa2f4c9beebc3ee041c2e868c256670d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.796.0/aosguard-linux-arm64"
        sha256 "2495a6c187236252b77a51851693a97544bb267f0d01e9b02794cb01ba7a0091"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.796.0/treehouse-linux-arm64"
        sha256 "d506bc7172bc41e83e1ed3697ab6e64d3569557b3d3a6dd828b3b2e2fa3711ac"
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
