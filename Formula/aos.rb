class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.653.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.653.0/aos-darwin-arm64"
    sha256 "1a086d10eda6e5829336d7fcbae33a8c36253569dca518e40db050bee05cb7a3"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.653.0/aoscompose-darwin-arm64"
      sha256 "1a086d10eda6e5829336d7fcbae33a8c36253569dca518e40db050bee05cb7a3"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.653.0/aosguard-darwin-arm64"
      sha256 "ae994160c7a8f97cc0ab854af5d830893c00a0eaedb742390da0afd279415ba9"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.653.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "d035ca8d392deba2cec376b3e609cf6130d31e2173ecbe8eea129dbc2ef22b1b"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.653.0/aos-linux-amd64"
      sha256 "a7000e846bdf7c61a191521900771044e0822bd6ff9e5e9aeb8cf33afe167450"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.653.0/aoscompose-linux-amd64"
        sha256 "a7000e846bdf7c61a191521900771044e0822bd6ff9e5e9aeb8cf33afe167450"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.653.0/aosguard-linux-amd64"
        sha256 "9feb148f4d13576bd4a28e66f7640b6e6036a2f9bd59a2aadbe395cb958c74b1"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.653.0/aterm-linux-amd64"
        sha256 "4d6119785c9aaf34f44290e269e48a6f4f120839218f369c8e445f1a92544e32"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.653.0/aos-linux-arm64"
      sha256 "a699c40da8737245d47dc80c9aeaa26af7fc40b2b008f9496e348ba125ae9037"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.653.0/aoscompose-linux-arm64"
        sha256 "a699c40da8737245d47dc80c9aeaa26af7fc40b2b008f9496e348ba125ae9037"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.653.0/aosguard-linux-arm64"
        sha256 "1a9605284329b9ddb37c151334f34b339c8094200f5f83be9deb6d9721de91f1"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.653.0/aterm-linux-arm64"
        sha256 "e34618bfc08f2e54e1ff05baca870aa47afaf33d66639036c1237858e50bee17"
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
