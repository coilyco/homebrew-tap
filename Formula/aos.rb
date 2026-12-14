class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.913.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.913.0/aos-darwin-arm64"
    sha256 "8b2277ca1f731d64766fa3b5f6d055608598e6fbca83fcd7099fe9416d88dec5"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.913.0/aoscompose-darwin-arm64"
      sha256 "8b2277ca1f731d64766fa3b5f6d055608598e6fbca83fcd7099fe9416d88dec5"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.913.0/aosguard-darwin-arm64"
      sha256 "dcb1c44b410c09a2e2459c2b6c5832ee7fa270252d81d4c6571c95dad6199dd9"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.913.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "2798d7b56cfa10fceb3bf3068e4421a97345371a1750a80aa7efa0f2c932a2d4"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.913.0/aos-linux-amd64"
      sha256 "9f7f67eb3200d89adccc5e55d97deb044568b3b7d087dcbef0310dbae31fec0b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.913.0/aoscompose-linux-amd64"
        sha256 "9f7f67eb3200d89adccc5e55d97deb044568b3b7d087dcbef0310dbae31fec0b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.913.0/aosguard-linux-amd64"
        sha256 "8866acb529c66d5cf51d52e7336bcc6221a672ff1d0ecd31cfb6eaf0f9fb263b"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.913.0/treehouse-linux-amd64"
        sha256 "b5273cd85e0c9f36bc01445fd01ae27263372e7ca841776d913004b3b4fb1784"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.913.0/aos-linux-arm64"
      sha256 "ca65514d0a465ff8f93bcb195eee37aaae17acc80fd1bcafbf32bb03c9845804"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.913.0/aoscompose-linux-arm64"
        sha256 "ca65514d0a465ff8f93bcb195eee37aaae17acc80fd1bcafbf32bb03c9845804"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.913.0/aosguard-linux-arm64"
        sha256 "7d6d209e173fdec0a3372fa89dadb9234c3611d19da3c4f2b06d4a88fc66ac7d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.913.0/treehouse-linux-arm64"
        sha256 "ea650b9aa224accf6ccb57b26fcfee307f2ffeeee6a9ae8b0208c5d66530e5bd"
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
