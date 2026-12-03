class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.766.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.766.0/aos-darwin-arm64"
    sha256 "cf50b58ba3fb016407f95997a8c3965563109e09f67bde925134b148d3bfd2ef"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.766.0/aoscompose-darwin-arm64"
      sha256 "cf50b58ba3fb016407f95997a8c3965563109e09f67bde925134b148d3bfd2ef"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.766.0/aosguard-darwin-arm64"
      sha256 "c9d7893a9fd74b5a38acadebe2d04463cd1aa932a7db7b56d8c2e39c3f26f51a"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.766.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "dad07d8ac3891ac52d810f6fc35a70e25957b855241a4f96ef04ab389586b8dc"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.766.0/aos-linux-amd64"
      sha256 "212b5a5d56bd8dff29bc218fe188eec764abefbdce1c700362d30e44428d7c15"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.766.0/aoscompose-linux-amd64"
        sha256 "212b5a5d56bd8dff29bc218fe188eec764abefbdce1c700362d30e44428d7c15"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.766.0/aosguard-linux-amd64"
        sha256 "bf45939e709b7d019dd28e7727df5c8c1247e5f1cff338aad816265066c5fc30"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.766.0/treehouse-linux-amd64"
        sha256 "86c63e88fb237227c7d48d24f7fddddbc4ae4741c7dc82717223cbca7dad2bb6"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.766.0/aos-linux-arm64"
      sha256 "13d87898ac5d49c37488b8bc9b55a6e3d7861e0935b8c2a176c8c35d603937c5"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.766.0/aoscompose-linux-arm64"
        sha256 "13d87898ac5d49c37488b8bc9b55a6e3d7861e0935b8c2a176c8c35d603937c5"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.766.0/aosguard-linux-arm64"
        sha256 "024b1af420895c94f5de85cb835c44c0c60999bd9e203270cd88879ee6f6ab16"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.766.0/treehouse-linux-arm64"
        sha256 "e2adf268604d4f6ecfe43d6cd23478ee0814b4bd7aa96ebf1dc0e7c69b5180c2"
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
