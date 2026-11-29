class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.714.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.714.0/aos-darwin-arm64"
    sha256 "90b40082f2dbb64a21606edc1fabb23b582d44a8935dfc90c0b0d9bd551ef4ef"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.714.0/aoscompose-darwin-arm64"
      sha256 "90b40082f2dbb64a21606edc1fabb23b582d44a8935dfc90c0b0d9bd551ef4ef"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.714.0/aosguard-darwin-arm64"
      sha256 "4be03eac16502c52f549c80daba197892d1c9407e77e46fb7ac8281590f57caf"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.714.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "c3ac656d8a87a7aa2a72afc8d4825d19da21172852732472a3ec1603163c676d"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.714.0/aos-linux-amd64"
      sha256 "c99ad4431ac113a64db05b7d099c392b41222d1d0dce523701ae35215bbf0cc0"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.714.0/aoscompose-linux-amd64"
        sha256 "c99ad4431ac113a64db05b7d099c392b41222d1d0dce523701ae35215bbf0cc0"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.714.0/aosguard-linux-amd64"
        sha256 "1d63963cf6b577eb7237fd857cca210ae343c873bfd8b8bdb14449abcaeb49e1"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.714.0/treehouse-linux-amd64"
        sha256 "1bbbb9f2fdd2c1e48856ae58ccf3cee95ddb578760629f2d49b8b17439c09c82"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.714.0/aos-linux-arm64"
      sha256 "3fd4faec763ef272fb919bbfd8486cbbcd48ea93f418244aa47c1f48daf6ddb6"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.714.0/aoscompose-linux-arm64"
        sha256 "3fd4faec763ef272fb919bbfd8486cbbcd48ea93f418244aa47c1f48daf6ddb6"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.714.0/aosguard-linux-arm64"
        sha256 "0d1b5a7cd5b91644045ff55a998e28afcf23c163e73a2533d3435c47544d4310"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.714.0/treehouse-linux-arm64"
        sha256 "03f6e09c74d24b58a6beb3970f9a296e8a6fe48f48b4c1fb761dbef125a79384"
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
