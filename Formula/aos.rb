class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.854.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.854.0/aos-darwin-arm64"
    sha256 "89816d344adb3229febce621c9b19b50df38fa73d84917340556c6eef9d1b896"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.854.0/aoscompose-darwin-arm64"
      sha256 "89816d344adb3229febce621c9b19b50df38fa73d84917340556c6eef9d1b896"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.854.0/aosguard-darwin-arm64"
      sha256 "2a09a6743a10b401ad676d87c021db20401afe7d60fadbc74484be26c3a3359a"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.854.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "5ebd2152e72184cd40661caa782fa0f57acc79629d490faf9df2dd8e00a16404"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.854.0/aos-linux-amd64"
      sha256 "d0105a0771862ddd5da7355755d87fa5cd27d4fb1ce5520eecbeaeef991ac9a8"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.854.0/aoscompose-linux-amd64"
        sha256 "d0105a0771862ddd5da7355755d87fa5cd27d4fb1ce5520eecbeaeef991ac9a8"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.854.0/aosguard-linux-amd64"
        sha256 "56de68a0629e36c7a4d0619ce1e141029f1b43d63584829b157f7e7f10bafd5e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.854.0/treehouse-linux-amd64"
        sha256 "78029dd781d2494ccef84aebfbdab0d7cd8a36217adc8e0ee0b3a128a3ee157e"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.854.0/aos-linux-arm64"
      sha256 "e047394e6a3fa16b0cbd58c73f92f7c1258c815eb0bd749e99df6e9cd40ca457"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.854.0/aoscompose-linux-arm64"
        sha256 "e047394e6a3fa16b0cbd58c73f92f7c1258c815eb0bd749e99df6e9cd40ca457"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.854.0/aosguard-linux-arm64"
        sha256 "cc9acd1787f18a16df201a216875d6e9abd8166c01079e507e21e6552bd69dfc"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.854.0/treehouse-linux-arm64"
        sha256 "117af73237297defeca2f2d4825523eb028475b4d8ef6c4f15ed91581074ea15"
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
