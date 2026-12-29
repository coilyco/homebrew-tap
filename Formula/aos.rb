class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1153.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1153.0/aos-darwin-arm64"
    sha256 "b9545b5ce19b4686a64c03705e0b3e7d7105aeb28c5b3db29b7e80cd9461188e"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1153.0/aoscompose-darwin-arm64"
      sha256 "b9545b5ce19b4686a64c03705e0b3e7d7105aeb28c5b3db29b7e80cd9461188e"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1153.0/aosguard-darwin-arm64"
      sha256 "e043593d67dec2d83dd916ea0d13954c2b5b82d3f28505e56f7871bf0c867a72"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1153.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "bdd1ed7d2b63e185c32d4a57661feb16d11611ce048065b0c0650a1ad4601012"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1153.0/aos-linux-amd64"
      sha256 "334e9c207d5bcd276764a54a3ae458699cd157b70acbe9991c1da3efefd6802f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1153.0/aoscompose-linux-amd64"
        sha256 "334e9c207d5bcd276764a54a3ae458699cd157b70acbe9991c1da3efefd6802f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1153.0/aosguard-linux-amd64"
        sha256 "904bf621cd8e1aa5d2e0a7333f3a558b6327bef9a7010665030028185b6e673a"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1153.0/treehouse-linux-amd64"
        sha256 "1c195d21ae52837577d03723163f8c4d8d5ef4f84620bc7555877b8f55b2c4ef"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1153.0/aos-linux-arm64"
      sha256 "86a975b87258e692eee447f66d7e2e3011aa8d5a7d7c9649fc9525c4e3146bd9"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1153.0/aoscompose-linux-arm64"
        sha256 "86a975b87258e692eee447f66d7e2e3011aa8d5a7d7c9649fc9525c4e3146bd9"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1153.0/aosguard-linux-arm64"
        sha256 "6ba2bef903126f14f148453056fe5e5774a918d764f2dc2e9b82f9b06eafa675"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1153.0/treehouse-linux-arm64"
        sha256 "3905499e24df76b8a2f0b83f56cb4ce108b5d5cdf54ad3deb9963bc3107f3425"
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
