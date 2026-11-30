class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.728.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.728.0/aos-darwin-arm64"
    sha256 "e00714e3d0e20b12d5ec5e2f1d69a105eeff4a712df466db3cee1bb7896255bb"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.728.0/aoscompose-darwin-arm64"
      sha256 "e00714e3d0e20b12d5ec5e2f1d69a105eeff4a712df466db3cee1bb7896255bb"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.728.0/aosguard-darwin-arm64"
      sha256 "788109f8722ab840abe101f0fbef369e569a2dbf251631882b30ed183e606764"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.728.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "1ddde88d3e7becae5695418dbd455a58080106413d52fd47239eeb4d1ddff9d1"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.728.0/aos-linux-amd64"
      sha256 "d12ad97725408a4905559c64eb2311f00f1501c52af18b6fd6b0b9967a0085c8"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.728.0/aoscompose-linux-amd64"
        sha256 "d12ad97725408a4905559c64eb2311f00f1501c52af18b6fd6b0b9967a0085c8"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.728.0/aosguard-linux-amd64"
        sha256 "a224b9d83bad3fe291bc6aced8ecf68f42b55d80fbc4d60a0f842c3c0fce4c74"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.728.0/treehouse-linux-amd64"
        sha256 "b3cf23abc085cb7e86414d1ed843e5ba53531b1518857fb883aee33ceaa4f2c0"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.728.0/aos-linux-arm64"
      sha256 "f2cb210155e1c5cbd649b84088cff5bb0b6125aae972655ac724316e207368f2"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.728.0/aoscompose-linux-arm64"
        sha256 "f2cb210155e1c5cbd649b84088cff5bb0b6125aae972655ac724316e207368f2"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.728.0/aosguard-linux-arm64"
        sha256 "a72c3e6c8fa0a7c3164e1d4f0f66abae1e6fc016d7ab3a8a1f4455299bd6a05c"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.728.0/treehouse-linux-arm64"
        sha256 "e080b4f97a1489ac68903f85729f827cdd880e35c9152e96aa871e0af90d7bb3"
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
