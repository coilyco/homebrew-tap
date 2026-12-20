class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.998.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.998.0/aos-darwin-arm64"
    sha256 "61f1e49426ac0f532b42ccba5efa258684d7312f4af38f83a07b424fd49f3163"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.998.0/aoscompose-darwin-arm64"
      sha256 "61f1e49426ac0f532b42ccba5efa258684d7312f4af38f83a07b424fd49f3163"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.998.0/aosguard-darwin-arm64"
      sha256 "fa257054d6961c5a0aa344755abb3955c69d5ab301a7e625e588de403937ce6f"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.998.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "64835e7223dbaecf71c4147b5deb0715d70efb8718dc8b7727ecfdfc5833411c"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.998.0/aos-linux-amd64"
      sha256 "c044fd6ca38905a410befb7ffabe06b678a33b9653afe10f0acb1dfcc0b2e5b0"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.998.0/aoscompose-linux-amd64"
        sha256 "c044fd6ca38905a410befb7ffabe06b678a33b9653afe10f0acb1dfcc0b2e5b0"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.998.0/aosguard-linux-amd64"
        sha256 "c51da45be3445db3c530c9d449aebb470785abd4a6f933bd5c39a122e2d562c5"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.998.0/treehouse-linux-amd64"
        sha256 "31750af66874ac1faa1229e226d8a094712cce0aa11a8e90dd1f7928843398a5"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.998.0/aos-linux-arm64"
      sha256 "546e6c26d90c8c1a2c21570023e31f0a47b9b7c8a8798f5b7be7df7adfbb58da"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.998.0/aoscompose-linux-arm64"
        sha256 "546e6c26d90c8c1a2c21570023e31f0a47b9b7c8a8798f5b7be7df7adfbb58da"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.998.0/aosguard-linux-arm64"
        sha256 "deca4a12472e20478a258b7812ed22f1a594cd3143478e5973a5aaf39f98c744"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.998.0/treehouse-linux-arm64"
        sha256 "74acf342813c99598cadf91ea1ba9117c16c0c5dbf96a39d4bd8dc4380369db9"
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
