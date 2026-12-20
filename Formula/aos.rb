class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1002.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1002.0/aos-darwin-arm64"
    sha256 "8e836d4b98ebcb56d447438c6b18e7c6b32c59e8d1cf7da48d258c619438719b"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1002.0/aoscompose-darwin-arm64"
      sha256 "8e836d4b98ebcb56d447438c6b18e7c6b32c59e8d1cf7da48d258c619438719b"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1002.0/aosguard-darwin-arm64"
      sha256 "9e63f4dfcf1c7c3c766fb8d296754d189f1b46654c093376f3047ab68bf6172b"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1002.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "a33e0397496a97f50a33760302bf53b2be7e8734cf55bf6dd01b9b6db31c0579"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1002.0/aos-linux-amd64"
      sha256 "e723bf709dba3e9de854b05d4aab08dd25be6a4991744760c40d01bd0980cd74"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1002.0/aoscompose-linux-amd64"
        sha256 "e723bf709dba3e9de854b05d4aab08dd25be6a4991744760c40d01bd0980cd74"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1002.0/aosguard-linux-amd64"
        sha256 "2f14202cfc4b58a8078aa0eadccda2362559273f7fff317b13df82e1e3cc40b1"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1002.0/treehouse-linux-amd64"
        sha256 "4ab4d127d78626b70936a1d12cdc8c3f52de07d6c94ccc5ec5d77f324b8de97c"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1002.0/aos-linux-arm64"
      sha256 "f3ec3df5cd9c43e949b6eaa06c75b3c7908d558e900e8519b5d71ea83015991d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1002.0/aoscompose-linux-arm64"
        sha256 "f3ec3df5cd9c43e949b6eaa06c75b3c7908d558e900e8519b5d71ea83015991d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1002.0/aosguard-linux-arm64"
        sha256 "1ff4ea80c39ca9ab631ac39d75306d45433e14d78d46f23060992d9e3ae83945"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1002.0/treehouse-linux-arm64"
        sha256 "730a8f03d63fa7c5545086485187efc9d3ee15220bedb10ba80f70613f3b96bd"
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
