class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.687.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.687.0/aos-darwin-arm64"
    sha256 "a0cc8c251cdd8274ff835984e752f97be498b6294aef0f0192104bef0baa31d7"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.687.0/aoscompose-darwin-arm64"
      sha256 "a0cc8c251cdd8274ff835984e752f97be498b6294aef0f0192104bef0baa31d7"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.687.0/aosguard-darwin-arm64"
      sha256 "9a9cf3f7bf01851652b84faa7f04aadf6a29de102700263283dbf475bcd300fc"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.687.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "ad7296d6b68823f803e3967eef82222254ecb42c15039f3d6ae5dcba739d94b9"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.687.0/aos-linux-amd64"
      sha256 "ae6acdfa4e947c10723ad9bd0d826006c86e7ed2841cb81d24dfdf56e9366c75"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.687.0/aoscompose-linux-amd64"
        sha256 "ae6acdfa4e947c10723ad9bd0d826006c86e7ed2841cb81d24dfdf56e9366c75"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.687.0/aosguard-linux-amd64"
        sha256 "a8a1b0105cd9b323e56557910e29f321485245d7d6e19278fc990f98945edb2b"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.687.0/aterm-linux-amd64"
        sha256 "4809ad129231dadfc3089fccbfbb4f50b94bcfb0e604098ae6028ca1ffbbb089"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.687.0/aos-linux-arm64"
      sha256 "aa1d6995b20fd32a091b3a7fd19d4e4dd43c0e43c5fdc8e549391bf7d8c38bab"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.687.0/aoscompose-linux-arm64"
        sha256 "aa1d6995b20fd32a091b3a7fd19d4e4dd43c0e43c5fdc8e549391bf7d8c38bab"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.687.0/aosguard-linux-arm64"
        sha256 "dfede607d0a2919d4d5258875179fae8e58504dfe5c8587c3416db3d2698d52c"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.687.0/aterm-linux-arm64"
        sha256 "65b345da91ba4d4984c4e8b91751115144265956c12cf449aab1736bacd510b3"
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
