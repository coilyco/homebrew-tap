class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.882.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.882.0/aos-darwin-arm64"
    sha256 "0b0b944a4afc834c064969a79a415f07e4c0dd05e0d449c1c6424eb07b7b100c"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.882.0/aoscompose-darwin-arm64"
      sha256 "0b0b944a4afc834c064969a79a415f07e4c0dd05e0d449c1c6424eb07b7b100c"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.882.0/aosguard-darwin-arm64"
      sha256 "d1a8932c24ba48bd3e7849a0729808931f740f49995dfa13a6800824454d7cb2"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.882.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "135e63740dc5dfa92c218f63f6544a918fc154ba5254c73ccb73e820e35631ee"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.882.0/aos-linux-amd64"
      sha256 "6d7eb300a5d3d96a0a8d0e5e70c1455d619385b639b0df6d56f313088f8cfca2"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.882.0/aoscompose-linux-amd64"
        sha256 "6d7eb300a5d3d96a0a8d0e5e70c1455d619385b639b0df6d56f313088f8cfca2"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.882.0/aosguard-linux-amd64"
        sha256 "b8d25b008700970befc812c2886de2044887a6ff40e5d6dafd69084419f72a8e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.882.0/treehouse-linux-amd64"
        sha256 "a0dd222bce13359d83019d426f4cee3f70a8897557433a4bbfadb5faf9ed2b72"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.882.0/aos-linux-arm64"
      sha256 "4a4091491d7bd2bd200f075268d9abe0fc67f204a27b2ed97db74d5f3e568d95"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.882.0/aoscompose-linux-arm64"
        sha256 "4a4091491d7bd2bd200f075268d9abe0fc67f204a27b2ed97db74d5f3e568d95"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.882.0/aosguard-linux-arm64"
        sha256 "fd6ba55584430d2c7d7a485dbd9f80071bdd0b57ac883b2b69843972817111a4"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.882.0/treehouse-linux-arm64"
        sha256 "1fe8a5a3daa3a80533be6792f359a75e257fd7534deb07604f3b25e1c8aa1555"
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
