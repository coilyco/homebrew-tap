class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.751.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.751.0/aos-darwin-arm64"
    sha256 "d66c84737b9ca0df2744ed68ae6760a4cb2b1b4a803cc587e6813bb89c2cf96e"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.751.0/aoscompose-darwin-arm64"
      sha256 "d66c84737b9ca0df2744ed68ae6760a4cb2b1b4a803cc587e6813bb89c2cf96e"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.751.0/aosguard-darwin-arm64"
      sha256 "e278d060b3a24d42c5655835d3729348229ccc805f7c4ef56162f12431f3f956"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.751.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "44a66c04e999468ae3a572a40aa822d5a690d03b18258aed30ced4fc2e36368d"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.751.0/aos-linux-amd64"
      sha256 "820f8e352ae59042f15df0886d6a4b5b4affe9d4dc36f2e0ed7636d0cdb707fe"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.751.0/aoscompose-linux-amd64"
        sha256 "820f8e352ae59042f15df0886d6a4b5b4affe9d4dc36f2e0ed7636d0cdb707fe"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.751.0/aosguard-linux-amd64"
        sha256 "b4db88e8b49ed5987376d4523a5f963be3e62bb6dd09cac64416a8585e5f8978"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.751.0/treehouse-linux-amd64"
        sha256 "c4e0c893be7456875815e3b62c6cbf3b08ee4504c6461ff41e3ad67ac96958b6"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.751.0/aos-linux-arm64"
      sha256 "b7c0e3a1c54a08a502b22620237b2353165255188486aeb399256f5eddb430d4"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.751.0/aoscompose-linux-arm64"
        sha256 "b7c0e3a1c54a08a502b22620237b2353165255188486aeb399256f5eddb430d4"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.751.0/aosguard-linux-arm64"
        sha256 "37c95d375dc4fdca0b4e24592d2365197c3de16fa9c46027d83663d3d49c9972"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.751.0/treehouse-linux-arm64"
        sha256 "c3e76ce329faa519ea729be665d55052a82027aa4b7e20904fb65af7203b00d9"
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
