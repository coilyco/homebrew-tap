class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.688.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.688.0/aos-darwin-arm64"
    sha256 "26970de14807b67a740f075109f9c316d12bbcb3d49514ee00061a0a5d643548"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.688.0/aoscompose-darwin-arm64"
      sha256 "26970de14807b67a740f075109f9c316d12bbcb3d49514ee00061a0a5d643548"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.688.0/aosguard-darwin-arm64"
      sha256 "5ab9799c913313d19e6eabde219bfd31edfe2a59f7de83488877c7cfcb3e1c06"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.688.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "587b61e6830fd017299070aedd4ce25263df91d384742317c372aa8c5c5dc455"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.688.0/aos-linux-amd64"
      sha256 "86ddca711ac3f6ebe74c8c71d515b74a3f31e62ea2ddb9276cc99330f64ea248"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.688.0/aoscompose-linux-amd64"
        sha256 "86ddca711ac3f6ebe74c8c71d515b74a3f31e62ea2ddb9276cc99330f64ea248"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.688.0/aosguard-linux-amd64"
        sha256 "e5548b64ed55a29d07b444e5b5b3e161215a51afc69c41bc23dccfef7371cee5"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.688.0/aterm-linux-amd64"
        sha256 "6a36b0c8a1e32f95d7fe63a80a1bd64027a41d29416f81ff56a5bbd582a86cf5"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.688.0/aos-linux-arm64"
      sha256 "457726443f755e73ac5b97e8095e141f977187b7027c57924f3168d2514e055f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.688.0/aoscompose-linux-arm64"
        sha256 "457726443f755e73ac5b97e8095e141f977187b7027c57924f3168d2514e055f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.688.0/aosguard-linux-arm64"
        sha256 "ab17b434edc79b2789b3be791e001b97db270fad9d715248f9a180855c49c973"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.688.0/aterm-linux-arm64"
        sha256 "2524ef4a5f7afb00957a561e8d7b91db622c60cbbd231f086011e8dabb4a53ee"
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
