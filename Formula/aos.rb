class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.812.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.812.0/aos-darwin-arm64"
    sha256 "6cb38e3ad27a982b991102b6e597eca74f251e36254e9a90055bf75262566a20"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.812.0/aoscompose-darwin-arm64"
      sha256 "6cb38e3ad27a982b991102b6e597eca74f251e36254e9a90055bf75262566a20"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.812.0/aosguard-darwin-arm64"
      sha256 "d3821f50c8387f7a72efbe47b3036f64151ead905ef2b8b18680bbaae36b5a83"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.812.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "8480f3052414e2d482019ffa46bcabaed8f22ae2baa7088c73e38820d747d349"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.812.0/aos-linux-amd64"
      sha256 "784a0d4adffc7f9acfd2ab04a9eb865f8aae30d423cbb79adbedbeff98c98377"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.812.0/aoscompose-linux-amd64"
        sha256 "784a0d4adffc7f9acfd2ab04a9eb865f8aae30d423cbb79adbedbeff98c98377"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.812.0/aosguard-linux-amd64"
        sha256 "2361b74d87b6b6fecc64acce724f1490bc7ef9e00498c40fd9dbdbf152aceb27"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.812.0/treehouse-linux-amd64"
        sha256 "d037221777d76d5e53802d7ac692c3d4a68b669212cdadb04cd856abc9774f18"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.812.0/aos-linux-arm64"
      sha256 "95c0027cd7b917a2e391d0066ae0331da030c3c54ca9fdff911a26c563540fd4"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.812.0/aoscompose-linux-arm64"
        sha256 "95c0027cd7b917a2e391d0066ae0331da030c3c54ca9fdff911a26c563540fd4"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.812.0/aosguard-linux-arm64"
        sha256 "b545ebfe96d940f2f0a10a665cb2d35d520bf6a772c014476e188b069d7e0418"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.812.0/treehouse-linux-arm64"
        sha256 "b2d55ed0e697bd68287e7e14c5941bb5abcb6bbe30fc7c116196b6281a4b0cd8"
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
