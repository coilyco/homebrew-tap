class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.871.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.871.0/aos-darwin-arm64"
    sha256 "522a9f284648c15f320b13a796d5fba488651cb79c83011ca85d008c710dc03f"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.871.0/aoscompose-darwin-arm64"
      sha256 "522a9f284648c15f320b13a796d5fba488651cb79c83011ca85d008c710dc03f"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.871.0/aosguard-darwin-arm64"
      sha256 "bdbfb66e83991b1f2f2f6a7fb0464943ffa1dab27bcf209eb0675e202795ead6"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.871.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "0b34d9305f87424198eea78f498fd99871d8a76c47aa04b08677d4856f94a221"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.871.0/aos-linux-amd64"
      sha256 "8082b8a595ae07e50aa0c7a4014b1201d968e3e68fcd1b4d64a52c47ac2350c9"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.871.0/aoscompose-linux-amd64"
        sha256 "8082b8a595ae07e50aa0c7a4014b1201d968e3e68fcd1b4d64a52c47ac2350c9"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.871.0/aosguard-linux-amd64"
        sha256 "335baffba569f9f1bab578416547cadfeeaa9e8ee58a1f5263884119cc447323"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.871.0/treehouse-linux-amd64"
        sha256 "4ad4e994579762ebb1a1598013150640ee801990181e3990dd7509f034142efd"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.871.0/aos-linux-arm64"
      sha256 "b3df8ea46cd568d71122bf22172290a88c61bd45095e38801b42a20aad79c3f8"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.871.0/aoscompose-linux-arm64"
        sha256 "b3df8ea46cd568d71122bf22172290a88c61bd45095e38801b42a20aad79c3f8"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.871.0/aosguard-linux-arm64"
        sha256 "fae2c7db73a94ae57f7ec9554c0445d28ab47df8bbdc12cadac83a0f37dc9206"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.871.0/treehouse-linux-arm64"
        sha256 "705c1ff2b539b2244475439792f21f4f1d284becd7cbfe127bef7f48a0b6351d"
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
