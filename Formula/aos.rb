class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.929.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.929.0/aos-darwin-arm64"
    sha256 "36b27417a5854a68ed2ef929b3268ec99214ed4f00efd9a8b1a9d99d14b6e98e"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.929.0/aoscompose-darwin-arm64"
      sha256 "36b27417a5854a68ed2ef929b3268ec99214ed4f00efd9a8b1a9d99d14b6e98e"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.929.0/aosguard-darwin-arm64"
      sha256 "8980bce1bc859e3f6b199e876039625f05b57f1e146544071353e683e63e4af8"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.929.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "a1a7e98ccbe7c193a36e523c1e2e3833ba75751db301d0227e74431b4c1abad2"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.929.0/aos-linux-amd64"
      sha256 "2bcbe275c3e3b7c6bdb19c02ffbc877a9fe4dbccb3de83ef63967d6597d5f011"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.929.0/aoscompose-linux-amd64"
        sha256 "2bcbe275c3e3b7c6bdb19c02ffbc877a9fe4dbccb3de83ef63967d6597d5f011"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.929.0/aosguard-linux-amd64"
        sha256 "c0792e06ba90f1d8dc401cf2f5d2aa001bf4f2b5316a8788836af87620342701"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.929.0/treehouse-linux-amd64"
        sha256 "c058bd15b11fa22700b5bd9815b1c113936fbf70b9d7d1b3d99716a10b2d29c3"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.929.0/aos-linux-arm64"
      sha256 "0f19ed683849fc816690d5aa970897ff346b0ce31b87b3152ac9364f942bbb73"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.929.0/aoscompose-linux-arm64"
        sha256 "0f19ed683849fc816690d5aa970897ff346b0ce31b87b3152ac9364f942bbb73"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.929.0/aosguard-linux-arm64"
        sha256 "92dda0084cdaad6d7fb012afac4b16c6b58b6b826a958a3b1fd4424c8412da3a"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.929.0/treehouse-linux-arm64"
        sha256 "d3242d2fb3a184c1aa909cb44e0a098ddb0d63c235a6db77e4578f7c5ebf01f1"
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
