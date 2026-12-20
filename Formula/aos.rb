class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1013.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1013.0/aos-darwin-arm64"
    sha256 "d7baf96cacde7e8bfcd8e034870839d741bdeb4a6516b5809e8c32f21e5794ff"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1013.0/aoscompose-darwin-arm64"
      sha256 "d7baf96cacde7e8bfcd8e034870839d741bdeb4a6516b5809e8c32f21e5794ff"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1013.0/aosguard-darwin-arm64"
      sha256 "50adbaec2136a71c8ca0f2efdf70d9ba9ad69298683d5f94b09fec9a569e1486"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1013.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "0e1507d6f96c63450cf4fb2da6461d027baa58c931f0e7a504108b53b875b36e"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1013.0/aos-linux-amd64"
      sha256 "9cca96b162abf7bd24e11f38a95cbbf235764772bdc7aea1b0c5eb06ea4c127d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1013.0/aoscompose-linux-amd64"
        sha256 "9cca96b162abf7bd24e11f38a95cbbf235764772bdc7aea1b0c5eb06ea4c127d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1013.0/aosguard-linux-amd64"
        sha256 "515f54f63a02d7479aa2e3a486281934782a96db96beba14d6f2f4b9b9eb904d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1013.0/treehouse-linux-amd64"
        sha256 "15ac3937ad1defc2deb5a1f8696acee1a09483a9e4278d17b4db51dcd54e4b4b"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1013.0/aos-linux-arm64"
      sha256 "41244cb62f83cc98577bfec6d632fdabe3748b3b8b92136fcb98e44e1ce3c00f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1013.0/aoscompose-linux-arm64"
        sha256 "41244cb62f83cc98577bfec6d632fdabe3748b3b8b92136fcb98e44e1ce3c00f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1013.0/aosguard-linux-arm64"
        sha256 "08179decd47bcd9f0199ff9fabc7197068b22db685d929ff3abca86026a0d1a2"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1013.0/treehouse-linux-arm64"
        sha256 "ac74b185aea9f18d5b8cc6cdadac6e6ee710837a5cd8f12862b3191aad90b8e4"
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
