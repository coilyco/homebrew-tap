class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.883.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.883.0/aos-darwin-arm64"
    sha256 "cfd46a4dcf9ef9587f9753679acf377b88e60f1a428f8d1ecb246209246e1c17"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.883.0/aoscompose-darwin-arm64"
      sha256 "cfd46a4dcf9ef9587f9753679acf377b88e60f1a428f8d1ecb246209246e1c17"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.883.0/aosguard-darwin-arm64"
      sha256 "0e20c16ad63dcfa9b729cc0e9347442173eaac8d785d741bd22cbf55ea67bca2"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.883.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "3ed973cc6d4a4d70ac401ce191d10beb429551478bb354ece7b7b96ba37d69c9"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.883.0/aos-linux-amd64"
      sha256 "544a1b9c256ac7c84341f906687c3d25ae9d1671c975b00352b8e65f09eb979a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.883.0/aoscompose-linux-amd64"
        sha256 "544a1b9c256ac7c84341f906687c3d25ae9d1671c975b00352b8e65f09eb979a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.883.0/aosguard-linux-amd64"
        sha256 "f01a51d5214cb564859f649329c1aca275aa52bc1e0c9cb0e8c37daf92e90cbc"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.883.0/treehouse-linux-amd64"
        sha256 "436168785b93b2d233b1283349e7ad6ed4072651a51b7889cc167737277eb2bb"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.883.0/aos-linux-arm64"
      sha256 "ee020a36573d1f1d32100e898ccc32b0931cd1ca65005d3fd82f03e10b815c98"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.883.0/aoscompose-linux-arm64"
        sha256 "ee020a36573d1f1d32100e898ccc32b0931cd1ca65005d3fd82f03e10b815c98"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.883.0/aosguard-linux-arm64"
        sha256 "5bfbd376f55ecc58a7e65ecb6e4cf177b87fe31392ebc26fd3fcd4eab2e022f4"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.883.0/treehouse-linux-arm64"
        sha256 "209200e2be544f2774cdf60797cadaf9692fc263ba87bc303e32e95e0f1053f6"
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
