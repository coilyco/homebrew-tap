class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.696.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.696.0/aos-darwin-arm64"
    sha256 "fec303474edd43b0b5cc309592e015c64b1b685a7e8f1397945baf420020ec25"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.696.0/aoscompose-darwin-arm64"
      sha256 "fec303474edd43b0b5cc309592e015c64b1b685a7e8f1397945baf420020ec25"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.696.0/aosguard-darwin-arm64"
      sha256 "2b614d1c48dbc5449b2037fd5cd45683cc2d7b113e36e9d30556246f54e99def"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.696.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "24b0e27d82164f76d1a8db2b62c8b0d4ff65695ec3f72ae0860a60be16c29623"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.696.0/aos-linux-amd64"
      sha256 "878113372c9442bad8b52c6c5679105ec57e0f2f08f0ebe77d3f0c6615cda897"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.696.0/aoscompose-linux-amd64"
        sha256 "878113372c9442bad8b52c6c5679105ec57e0f2f08f0ebe77d3f0c6615cda897"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.696.0/aosguard-linux-amd64"
        sha256 "41736191e747ce113df8fd860aa5e9f8d4fa25d55427a23c5f334314a403cf3a"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.696.0/aterm-linux-amd64"
        sha256 "be60f8455edf16309b4808a76f2fc7fd2e48981c367c98be50b181e1e7e6ffa7"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.696.0/aos-linux-arm64"
      sha256 "8b7f99d4bedcdd72a69dcf4d685138e61d3a6b655cfe53aff39be5baa0226f25"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.696.0/aoscompose-linux-arm64"
        sha256 "8b7f99d4bedcdd72a69dcf4d685138e61d3a6b655cfe53aff39be5baa0226f25"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.696.0/aosguard-linux-arm64"
        sha256 "2a4e07b5e1534f8f25ce7b6df81d78acc15c64a758b44a5d462b05ca46e9c39b"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.696.0/aterm-linux-arm64"
        sha256 "748849fdde8a98f45fe328700f394cf2b245bdc521bb7667f5eb5aa5600fb0e6"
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
