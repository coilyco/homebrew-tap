class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.701.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.701.0/aos-darwin-arm64"
    sha256 "62c0507aa4a4630d0475d842f12b79b2b9975e06e8c0bba769e752b29a7e67e0"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.701.0/aoscompose-darwin-arm64"
      sha256 "62c0507aa4a4630d0475d842f12b79b2b9975e06e8c0bba769e752b29a7e67e0"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.701.0/aosguard-darwin-arm64"
      sha256 "d740d946e186e7cd224434af54b36534d125d5fed342603d9125ee037f596d9f"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.701.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "c77a583730a42979a8d92eb929e3fb9592dadb069c1455cdcb7f14ec05fbc402"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.701.0/aos-linux-amd64"
      sha256 "b7a6cf6cf265be93974a97f3c7396ee7cb47985053bc8a3d567453158a15abf6"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.701.0/aoscompose-linux-amd64"
        sha256 "b7a6cf6cf265be93974a97f3c7396ee7cb47985053bc8a3d567453158a15abf6"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.701.0/aosguard-linux-amd64"
        sha256 "bec0230da84769bb1d3d08fd227776ec919db5525a2363c1fc73549e4fa64bd8"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.701.0/treehouse-linux-amd64"
        sha256 "bceb69fbb4fe625dd091271571a4bdec491c852569080bf590a65f547e7fe041"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.701.0/aos-linux-arm64"
      sha256 "bf57015be4c365a0394cdfed0b34c19d9c95c638aeb4120d46e7665e15b9d4f6"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.701.0/aoscompose-linux-arm64"
        sha256 "bf57015be4c365a0394cdfed0b34c19d9c95c638aeb4120d46e7665e15b9d4f6"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.701.0/aosguard-linux-arm64"
        sha256 "3eebb95a2256143f2b134964b290e8098f341a72146b152040c319e4448d37d6"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.701.0/treehouse-linux-arm64"
        sha256 "c2ce771b6fd8bd3c7cbeec4eeb630dfc66b4b98a1fdb41ab5eab716c4c392531"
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
