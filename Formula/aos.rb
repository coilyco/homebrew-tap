class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.785.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.785.0/aos-darwin-arm64"
    sha256 "1b95e4d71e52b4729835bf1aed25b2d7350a2fc1921a5f4e932e8dc0e7bdb03f"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.785.0/aoscompose-darwin-arm64"
      sha256 "1b95e4d71e52b4729835bf1aed25b2d7350a2fc1921a5f4e932e8dc0e7bdb03f"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.785.0/aosguard-darwin-arm64"
      sha256 "a11581e39ee09fa6b1c3aea18c2b54ca7c1c7b1556d52db27883f4cf2557584c"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.785.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "dfa27263441dec95e578d5e18eea3e30ea64f33de3f7747baa76b2a873079591"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.785.0/aos-linux-amd64"
      sha256 "35303566993110d9051fabb99d18b0d1b54a26a08f31936411d16ad6338c1570"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.785.0/aoscompose-linux-amd64"
        sha256 "35303566993110d9051fabb99d18b0d1b54a26a08f31936411d16ad6338c1570"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.785.0/aosguard-linux-amd64"
        sha256 "02ce3ae5b5557e4f4c17210351208add604ae40831ef0b062e90576ce9d93ded"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.785.0/treehouse-linux-amd64"
        sha256 "28956e95c2a209627a8ce13825eace7340620b41add0133bebe978712f1b5082"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.785.0/aos-linux-arm64"
      sha256 "bbd946b30f6bdbbac273f38c84629ea3c6bee80244d1b7c17788ec080710e147"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.785.0/aoscompose-linux-arm64"
        sha256 "bbd946b30f6bdbbac273f38c84629ea3c6bee80244d1b7c17788ec080710e147"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.785.0/aosguard-linux-arm64"
        sha256 "6308a8b41f10bfb0c8efde49caf9625bd9a0769fd186f9ec0c5e12f95ccf28f3"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.785.0/treehouse-linux-arm64"
        sha256 "556d159530108b732f5a483690e598cb5e9e5223a86ad277b5a1e4a5c3911083"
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
