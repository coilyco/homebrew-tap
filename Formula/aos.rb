class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.672.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.672.0/aos-darwin-arm64"
    sha256 "93a4cf5426bdcc5d81d5faac4b646e2424861f02e790de5ddbb22de954caac71"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.672.0/aoscompose-darwin-arm64"
      sha256 "93a4cf5426bdcc5d81d5faac4b646e2424861f02e790de5ddbb22de954caac71"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.672.0/aosguard-darwin-arm64"
      sha256 "890d25d10178db2a79be043a3b03d7ab742a14d76215e66deba1395310ef9014"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.672.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "73600d6d64a656e31811e0c503c8f18642ba74f2043223a50312fbad90a090f2"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.672.0/aos-linux-amd64"
      sha256 "c35c94daafbb6515a026e2039fd9471388b4fa5f370107ab9e9e9985f850f86c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.672.0/aoscompose-linux-amd64"
        sha256 "c35c94daafbb6515a026e2039fd9471388b4fa5f370107ab9e9e9985f850f86c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.672.0/aosguard-linux-amd64"
        sha256 "1e282039f3070a30c05ab2138990dec7895f273806acb0ff9065df596bafcad8"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.672.0/aterm-linux-amd64"
        sha256 "9c109dcd958c2585dc1b6cccef91b1eacdf66905b101b151dcae75c1b615a5e5"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.672.0/aos-linux-arm64"
      sha256 "7135fe62570644d4ffb07a28280b9de0e790e81979eac0f7e2d908bad5a58632"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.672.0/aoscompose-linux-arm64"
        sha256 "7135fe62570644d4ffb07a28280b9de0e790e81979eac0f7e2d908bad5a58632"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.672.0/aosguard-linux-arm64"
        sha256 "0b6d84727e7fc6e17e62071fe3b0c4152b793933c5ec5c5a140ad1c03473641e"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.672.0/aterm-linux-arm64"
        sha256 "afafbfdb8c0db28e964b557d352071d86dc234576d2bc5db37a10c79b5908f8a"
      end
    end
  end

  def install
    bin.install Dir["aos-*"].first => "aos"
    resource("aoscompose").stage { bin.install Dir["aoscompose-*"].first => "aoscompose" }
    bin.install_symlink bin/"aoscompose" => "aoscomposed"
    resource("aosguard").stage { bin.install Dir["aosguard-*"].first => "aosguard" }
    # macOS installs the signed bundle, whole (:nounzip) because a stage would
    # step into it, and links bin/aterm to its executable. See docs/aos-cli.md.
    if OS.mac?
      resource("aterm").stage do
        system "tar", "-xzf", Dir["*.tar.gz"].first, "-C", prefix
      end
      bin.install_symlink prefix/"Treehouse.app/Contents/MacOS/aterm"
    else
      resource("aterm").stage { bin.install Dir["aterm-*"].first => "aterm" }
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
