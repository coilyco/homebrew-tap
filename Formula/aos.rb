class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1098.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1098.0/aos-darwin-arm64"
    sha256 "72ddada035417da5b1462b40ab012cedb1d51a282f70f5484e4ee37c241f3ec9"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1098.0/aoscompose-darwin-arm64"
      sha256 "72ddada035417da5b1462b40ab012cedb1d51a282f70f5484e4ee37c241f3ec9"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1098.0/aosguard-darwin-arm64"
      sha256 "0eb71a7513f3515769d6617bc9c1864dafc679b5cd76009686260941e05785ce"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1098.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "7bc8d8bda7cd3eabff2d899e05ef75b00c09eb0d572a7affbb0bfdb8038eed13"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1098.0/aos-linux-amd64"
      sha256 "92a70a86dfff97c2bd1f1fc10bf4f0f9ee9d3f3f77705a5129c491f4abbc336b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1098.0/aoscompose-linux-amd64"
        sha256 "92a70a86dfff97c2bd1f1fc10bf4f0f9ee9d3f3f77705a5129c491f4abbc336b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1098.0/aosguard-linux-amd64"
        sha256 "ea59b17a4b3a42ddcedca7984384b4ab5cf9b76b6f9539321e4c4333c8f68718"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1098.0/treehouse-linux-amd64"
        sha256 "f8a02c1242ddf986f8528520af46f87300dbbfe067ed9a2f6c76e32648f4f48d"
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
