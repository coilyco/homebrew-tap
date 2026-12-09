class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.786.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.786.0/aos-darwin-arm64"
    sha256 "14ad85c71f5191cc0f452c8f4fdd60f2addc98ce2cf16715a64a204e1233b084"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.786.0/aoscompose-darwin-arm64"
      sha256 "14ad85c71f5191cc0f452c8f4fdd60f2addc98ce2cf16715a64a204e1233b084"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.786.0/aosguard-darwin-arm64"
      sha256 "1d9d148db97c4b5d3213e4fdf453a279f0de2a82bb2371d032a60e6bab934e0f"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.786.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "efc8c89d1292a47cb28277f98b61c1bd6f8a59937ce53f3588c0140e9b2ff431"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.786.0/aos-linux-amd64"
      sha256 "6e9e960f152462206a89c995464593036885ab4def2bc165df58aed11d7904cb"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.786.0/aoscompose-linux-amd64"
        sha256 "6e9e960f152462206a89c995464593036885ab4def2bc165df58aed11d7904cb"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.786.0/aosguard-linux-amd64"
        sha256 "88b74613c038455d4019809e87eb0d80544c8ed265d3a2b1523dce8f444e9bd0"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.786.0/treehouse-linux-amd64"
        sha256 "ba7a7b0440af177ffec8d3ea082e67f2b26b5c6b3fe10fb37e96c88d68426038"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.786.0/aos-linux-arm64"
      sha256 "7b92a8ed5790914e8d1a9dc9a4c3a6a88928126ce6658d155ca0bfd4439d9da0"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.786.0/aoscompose-linux-arm64"
        sha256 "7b92a8ed5790914e8d1a9dc9a4c3a6a88928126ce6658d155ca0bfd4439d9da0"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.786.0/aosguard-linux-arm64"
        sha256 "cce27eb9dda64fe57cd85010bc271a08188c6cde802ba70d6ef65e0527a67503"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.786.0/treehouse-linux-arm64"
        sha256 "66ab30e9b43bafca7e410c99ef891a40224393cf51f6ab4c0ef22d2a18f8d3f0"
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
