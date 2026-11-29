class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.695.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.695.0/aos-darwin-arm64"
    sha256 "ab409311e2a397ede90a356bb860534e418609929d4830f8670c5d9d04cefe67"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.695.0/aoscompose-darwin-arm64"
      sha256 "ab409311e2a397ede90a356bb860534e418609929d4830f8670c5d9d04cefe67"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.695.0/aosguard-darwin-arm64"
      sha256 "70e3496896eb46f22c7eff65be573fc5ff2d0154085aa6763e8e4ee8d5df09a5"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.695.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "a7d58d1b91ee31d95a2ae52eddb79c6024ade3d3daaa0bc4f1db8a12aae8d844"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.695.0/aos-linux-amd64"
      sha256 "edce488e2408a954767d591eb95d66a7c8fdd50074dd3b8d23d5cd5de450674c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.695.0/aoscompose-linux-amd64"
        sha256 "edce488e2408a954767d591eb95d66a7c8fdd50074dd3b8d23d5cd5de450674c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.695.0/aosguard-linux-amd64"
        sha256 "e05e381ba63a609ccd3e78bc41054a28e5324e3ae414e0b783770397deb909ed"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.695.0/aterm-linux-amd64"
        sha256 "c23d47f256c5be870916aa849914a0e0fb7717e33bc44e74f6bc3cc198165f00"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.695.0/aos-linux-arm64"
      sha256 "e18618dd1858abc112f5bad7630fbb6d6837be39218a9d9dbe89d9ce4eaed23a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.695.0/aoscompose-linux-arm64"
        sha256 "e18618dd1858abc112f5bad7630fbb6d6837be39218a9d9dbe89d9ce4eaed23a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.695.0/aosguard-linux-arm64"
        sha256 "0192f584d5e2b6c3bb6ba81a706874089ada04d10403c4f3d38957ddc0edeb4c"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.695.0/aterm-linux-arm64"
        sha256 "77ad34bd4b6221c5af0d5122fac95d9eac6d2afc6dd816a8b55a66a497deb1c8"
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
