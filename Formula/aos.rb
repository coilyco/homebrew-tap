class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1086.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1086.0/aos-darwin-arm64"
    sha256 "e7bc5d059f2d107b2c416a88e070f01ec1c1dd9af84e05c92b4e8843e6ad383a"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1086.0/aoscompose-darwin-arm64"
      sha256 "e7bc5d059f2d107b2c416a88e070f01ec1c1dd9af84e05c92b4e8843e6ad383a"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1086.0/aosguard-darwin-arm64"
      sha256 "a0d05a8ba700b503077df61c7cf9fcb04c858fc952a54a2765b1b95be18c65a8"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1086.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "01b780dd5b45c582af294d0aefa754f4da1825077d71dba695064ed95a067f79"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1086.0/aos-linux-amd64"
      sha256 "e2b288847d17379c730137dc6f9160d820cdd813afad657aa83ffd383dcf4e19"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1086.0/aoscompose-linux-amd64"
        sha256 "e2b288847d17379c730137dc6f9160d820cdd813afad657aa83ffd383dcf4e19"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1086.0/aosguard-linux-amd64"
        sha256 "c0cf93a24874ea805723548b908edb8eaee2f8fe63f6003638cf8f5bbcadc4b7"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1086.0/treehouse-linux-amd64"
        sha256 "4c5e0af5036d11c6934698bea6982584ddd693915b40281050ee5486f2af1a27"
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
