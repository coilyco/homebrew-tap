class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.691.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.691.0/aos-darwin-arm64"
    sha256 "ccb1aee0a64ac17cc9b1e52aac368b6016dd87b2eca4cfa692a2e78e21be51d7"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.691.0/aoscompose-darwin-arm64"
      sha256 "ccb1aee0a64ac17cc9b1e52aac368b6016dd87b2eca4cfa692a2e78e21be51d7"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.691.0/aosguard-darwin-arm64"
      sha256 "94769f541275f26af81592ecbe43504b5ccc3b91851432161becff062207ead9"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.691.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "17ab4984503a71bfd4c54d3c3369040276aeee069160d01c6717731071df9855"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.691.0/aos-linux-amd64"
      sha256 "37dbb118c630b7ab7472d4d8fe380671a5217b8599118829eff73dab56721a64"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.691.0/aoscompose-linux-amd64"
        sha256 "37dbb118c630b7ab7472d4d8fe380671a5217b8599118829eff73dab56721a64"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.691.0/aosguard-linux-amd64"
        sha256 "7c569657c845689f9a3dbe9bb2c1ca9126696b486ea9a3064aafa94ae4e143ac"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.691.0/aterm-linux-amd64"
        sha256 "1127f9255ec26b404aa72c942af022a847a91179423767db2147b3f28298e924"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.691.0/aos-linux-arm64"
      sha256 "3746f4d33d181e4c0f3e1ae7ff8f6432ed0d8d75ae88d0053501fdc0c631f8a4"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.691.0/aoscompose-linux-arm64"
        sha256 "3746f4d33d181e4c0f3e1ae7ff8f6432ed0d8d75ae88d0053501fdc0c631f8a4"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.691.0/aosguard-linux-arm64"
        sha256 "91e4c02bbba1a79075e315e6f9bf88b317e81dbcb5a48c9463c42b50b8f532da"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.691.0/aterm-linux-arm64"
        sha256 "386efd9b7896d9c07de3b1406ed7c4acec35345dba37144e48aeba591998c4f2"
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
