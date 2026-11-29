class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.690.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.690.0/aos-darwin-arm64"
    sha256 "c63c4a178f54793a021c314d7edd0dac122f4dbf4257c9b8e429914b76121e1b"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.690.0/aoscompose-darwin-arm64"
      sha256 "c63c4a178f54793a021c314d7edd0dac122f4dbf4257c9b8e429914b76121e1b"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.690.0/aosguard-darwin-arm64"
      sha256 "c5274b54894f358bbbf23da0922cb1b234bd630cba49f86097aca395549ca73a"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.690.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "cf7ba83db8eaa954ef856428eae22c85576f310e6c434e65a4977645ef158285"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.690.0/aos-linux-amd64"
      sha256 "3ebe486b2ef6842e00b05045a2c0ed693029972e20e2eaf74b1ec084e51112a1"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.690.0/aoscompose-linux-amd64"
        sha256 "3ebe486b2ef6842e00b05045a2c0ed693029972e20e2eaf74b1ec084e51112a1"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.690.0/aosguard-linux-amd64"
        sha256 "3ee524add037acf78e0a69cefd9ced235eeef0a1765ae770ec1b79b94fef4f8c"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.690.0/aterm-linux-amd64"
        sha256 "824c8ce8aabd0c3f4d98fba46ed4c2ec06b19544108a503109e1d99e4f5aed19"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.690.0/aos-linux-arm64"
      sha256 "f0dd9998b02b5d4ac241ff9bc8a672b7c3e13c05bf02e15002902d4ac5efa27f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.690.0/aoscompose-linux-arm64"
        sha256 "f0dd9998b02b5d4ac241ff9bc8a672b7c3e13c05bf02e15002902d4ac5efa27f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.690.0/aosguard-linux-arm64"
        sha256 "3fc61670eabef0c522df39da046e5a8e344bca712b0e15b72429e3df61478a6a"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.690.0/aterm-linux-arm64"
        sha256 "a53656c5aa0fcafcfe5d70886d4a3607fa9499367f3ca45de3a91fc169047c78"
      end
    end
  end

  def install
    bin.install Dir["aos-*"].first => "aos"
    resource("aoscompose").stage { bin.install Dir["aoscompose-*"].first => "aoscompose" }
    bin.install_symlink bin/"aoscompose" => "aoscomposed"
    resource("aosguard").stage { bin.install Dir["aosguard-*"].first => "aosguard" }
    # macOS installs the signed bundle, whole (:nounzip) because a stage would
    # step into it, and links bin/aterm to its executable. See docs/aos-cli.md.
    if OS.mac?
      resource("aterm").stage do
        system "tar", "-xzf", Dir["*.tar.gz"].first, "-C", prefix
      end
      bin.install_symlink prefix/"Treehouse.app/Contents/MacOS/aterm"
    else
      resource("aterm").stage { bin.install Dir["aterm-*"].first => "aterm" }
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
