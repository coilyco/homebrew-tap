class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.822.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.822.0/aos-darwin-arm64"
    sha256 "3f6f35487c5d0d80a1a8235f41bda338ada631c3aa72f946bd86c820f9c4a4e0"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.822.0/aoscompose-darwin-arm64"
      sha256 "3f6f35487c5d0d80a1a8235f41bda338ada631c3aa72f946bd86c820f9c4a4e0"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.822.0/aosguard-darwin-arm64"
      sha256 "dfe4ad6adc43366d649b621f6ddcde8d0579fde52dc35ef28502509404c5cc64"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.822.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "4f7e8a5dd18616ead221ef6cd8325f6d6e6602fbeb09c44016ee5bc4384e7849"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.822.0/aos-linux-amd64"
      sha256 "3bd90a62dd6b7320794a1326c1a4568348b92b5e8b5f85cfbf1c5e8be88242d2"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.822.0/aoscompose-linux-amd64"
        sha256 "3bd90a62dd6b7320794a1326c1a4568348b92b5e8b5f85cfbf1c5e8be88242d2"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.822.0/aosguard-linux-amd64"
        sha256 "c2831a6cbc69b67350cb4a69fec04ead6e1506ea13ee096a97207246a2443d4b"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.822.0/treehouse-linux-amd64"
        sha256 "de9d37fd1974d16ffa8bea571dcbc8fbd0d6b8e1135c4960bbb91ef41f64bfaa"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.822.0/aos-linux-arm64"
      sha256 "454319375e063222a4936d52930aa450b0d0dbd19be8a637204c1c498785ef0d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.822.0/aoscompose-linux-arm64"
        sha256 "454319375e063222a4936d52930aa450b0d0dbd19be8a637204c1c498785ef0d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.822.0/aosguard-linux-arm64"
        sha256 "84cc648f099cee8b2c78bb244be11626043f349fa7a460e5015047d5a80bdc65"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.822.0/treehouse-linux-arm64"
        sha256 "a31a98034dc3c8f73d2d2aafa64a8759d2bab10c7f89eb180004eb5d117779dd"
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
