class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1158.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1158.0/aos-darwin-arm64"
    sha256 "17ccf4abdb6d8c66d33692ab0b81856817b05488156f57b0d8df8ac61876318b"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1158.0/aoscompose-darwin-arm64"
      sha256 "17ccf4abdb6d8c66d33692ab0b81856817b05488156f57b0d8df8ac61876318b"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1158.0/aosguard-darwin-arm64"
      sha256 "7856b888bda70507eb7ce2efd0067afed20a81efdc185813ea0e00145fb0cba7"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1158.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "e88b84c9c9df097efed733a9fd9632d3f2885652d3b86e704dc9ac58a5bc0863"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1158.0/aos-linux-amd64"
      sha256 "a29a5faa9aacc105e985ad40ae9b1dcbd288655236d6a815a4d2212d9073f0f7"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1158.0/aoscompose-linux-amd64"
        sha256 "a29a5faa9aacc105e985ad40ae9b1dcbd288655236d6a815a4d2212d9073f0f7"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1158.0/aosguard-linux-amd64"
        sha256 "522cbf0e3bbfa89dfb8a2139e35e56227327cecb8b5c3bfa93f9a4b7be0b7f6d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1158.0/treehouse-linux-amd64"
        sha256 "2dcfd2b78fbad354f81d8c5fb35b9e6d17e7027219838c6e29c6a5d797fec3dd"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1158.0/aos-linux-arm64"
      sha256 "7893c91433d798b2349f50b6e50fc87cce585d9f5f0ee671ada582c08a676ec5"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1158.0/aoscompose-linux-arm64"
        sha256 "7893c91433d798b2349f50b6e50fc87cce585d9f5f0ee671ada582c08a676ec5"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1158.0/aosguard-linux-arm64"
        sha256 "c9961174e1f0f36dfb0085d81b4c5529f86cf95273047aba893d8ea57904257b"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1158.0/treehouse-linux-arm64"
        sha256 "90b3c0cd4048432a6f59eb3da4d79851916406ab60fac372df77a1d1beb53d83"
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
