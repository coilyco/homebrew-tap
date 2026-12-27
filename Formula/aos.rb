class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1119.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1119.0/aos-darwin-arm64"
    sha256 "79c5c49c52211f865c09af01ecc1939732df05d953b4ffc85d8f7d043d3dfe12"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1119.0/aoscompose-darwin-arm64"
      sha256 "79c5c49c52211f865c09af01ecc1939732df05d953b4ffc85d8f7d043d3dfe12"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1119.0/aosguard-darwin-arm64"
      sha256 "8977c6ab43b1033e354196e30566fa373695a70f9c8f5398f30f0e1b7c3b7cb9"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1119.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "c7c3e76bcd500e9fe8faf746e8aab2fd2506554e6430ce4d19f02a455c0fedfe"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1119.0/aos-linux-amd64"
      sha256 "eeaa65a0c14e89974684d2be4e14ec7a0b3bee11db77b9e67d4cc32ac471b41d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1119.0/aoscompose-linux-amd64"
        sha256 "eeaa65a0c14e89974684d2be4e14ec7a0b3bee11db77b9e67d4cc32ac471b41d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1119.0/aosguard-linux-amd64"
        sha256 "ed3a01751ad7e628c713b18baf8d90911e7096e65d7ee2e7b777a7410fd2a01b"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1119.0/treehouse-linux-amd64"
        sha256 "b449381a991b2d7f3d8b6da92e4c8a4328bcf5f748808e10d7284aaa1b4bf63b"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1119.0/aos-linux-arm64"
      sha256 "abefc4c17d63432ed0ef460251ac8b10b5e1f5744608b580a108acde99f0416a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1119.0/aoscompose-linux-arm64"
        sha256 "abefc4c17d63432ed0ef460251ac8b10b5e1f5744608b580a108acde99f0416a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1119.0/aosguard-linux-arm64"
        sha256 "695f7c3c91ce4ba3951b0cb937851bca66398857c87d6eb8108de7f3963bd65f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1119.0/treehouse-linux-arm64"
        sha256 "95697150bde531d22bbc44891311b0319c18ea19f44fd26013b73d2175ca3f55"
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
    # treectl is the command. treehouse and aterm are its aliases (COI-3338).
    bin.install_symlink bin/"treehouse" => "treectl"
    bin.install_symlink bin/"treehouse" => "aterm"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/treectl --version")
    assert_match version.to_s, shell_output("#{bin}/treehouse --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
