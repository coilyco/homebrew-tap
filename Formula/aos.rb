class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.789.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.789.0/aos-darwin-arm64"
    sha256 "39668070f7513cfcf4923fb1833c3c8644a3abd6e3461e2101f9e7381a2660b9"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.789.0/aoscompose-darwin-arm64"
      sha256 "39668070f7513cfcf4923fb1833c3c8644a3abd6e3461e2101f9e7381a2660b9"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.789.0/aosguard-darwin-arm64"
      sha256 "e76ca9095305b1b246b0750e5cefd28879e6a1947999b22633e7fe6c6f756f06"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.789.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "289148dd5563a8b43bab62bb6994bb076a394b3dd49a0e8a1807e8f95ae15426"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.789.0/aos-linux-amd64"
      sha256 "0d8e18008006573e28e1bfbb4dc6dcaf8679c5a015e9ebb83500344bdf254e57"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.789.0/aoscompose-linux-amd64"
        sha256 "0d8e18008006573e28e1bfbb4dc6dcaf8679c5a015e9ebb83500344bdf254e57"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.789.0/aosguard-linux-amd64"
        sha256 "2ac7b9ada9232aaac1bfef9ef4bbea25b4a6d05402eaa499494eb5c0e357646f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.789.0/treehouse-linux-amd64"
        sha256 "beacaf61841d9f50636a1fce0d3efdb529d282a5452b986b552c3ba86089ba34"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.789.0/aos-linux-arm64"
      sha256 "059a5a0014b9f5a2c2c946581b156bc7d6e62c48a35e2d638edb67b59dd1eafa"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.789.0/aoscompose-linux-arm64"
        sha256 "059a5a0014b9f5a2c2c946581b156bc7d6e62c48a35e2d638edb67b59dd1eafa"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.789.0/aosguard-linux-arm64"
        sha256 "2d0d87f437d30b6166a482d01a13c083cbf7f95bcfe5bb10d55ff89d5e36a23c"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.789.0/treehouse-linux-arm64"
        sha256 "6d875f31e3ea6e910d5b1e4d17a94969a33e4812f04077930b605c9d22ffac71"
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
