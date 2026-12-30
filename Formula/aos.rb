class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1187.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1187.0/aos-darwin-arm64"
    sha256 "2675b7f2e99c3c63c3752829ca44a3a23ff667ad73c5ff3a29e62365df198cd8"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1187.0/aoscompose-darwin-arm64"
      sha256 "2675b7f2e99c3c63c3752829ca44a3a23ff667ad73c5ff3a29e62365df198cd8"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1187.0/aosguard-darwin-arm64"
      sha256 "63e368ac826a147daa78ae907af920a19386a4d43f1beb8615efe3676176f6dd"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1187.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "4dd84c7e71af5b67f0aa0b1625ebb544a4017aae7aaafc721ebf84ddd806085f"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1187.0/aos-linux-amd64"
      sha256 "ff37865dfbcf444892b040058673797b94c9eb5926644b61af858fbebd5b2cce"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1187.0/aoscompose-linux-amd64"
        sha256 "ff37865dfbcf444892b040058673797b94c9eb5926644b61af858fbebd5b2cce"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1187.0/aosguard-linux-amd64"
        sha256 "8318335862a3fc9dcbe9679c8118b155e7f5bb138081b67ab8ad0306858bcfa4"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1187.0/treehouse-linux-amd64"
        sha256 "d23affd19283279cfaff9971c7a90182e239502c4f4c146f7c17e378e23021ed"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1187.0/aos-linux-arm64"
      sha256 "17ea6bbde1d8e3a24555811ecc45c4de4689d1b020b9e59b51d3372434847192"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1187.0/aoscompose-linux-arm64"
        sha256 "17ea6bbde1d8e3a24555811ecc45c4de4689d1b020b9e59b51d3372434847192"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1187.0/aosguard-linux-arm64"
        sha256 "15ada8854028caf11bf8ea0b0a483166c4ee6e8ef9e8b91f0e31dfb084f9eeb5"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1187.0/treehouse-linux-arm64"
        sha256 "295dc03ac0a3aff5e77a626c08f63ca1603bf8179cfb77763b0ca8b9fa549307"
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
