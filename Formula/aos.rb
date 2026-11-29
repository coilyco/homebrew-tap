class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.681.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.681.0/aos-darwin-arm64"
    sha256 "176ea2535230d5ac0be8cfe826fad7c10b25223760c786861ed2332ee24288b1"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.681.0/aoscompose-darwin-arm64"
      sha256 "176ea2535230d5ac0be8cfe826fad7c10b25223760c786861ed2332ee24288b1"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.681.0/aosguard-darwin-arm64"
      sha256 "4f563c7d2f97bb75e59e2a3b6e8c186ea4787b74f965d11dc70a1116516c31b0"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.681.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "829fb9f256f017a10b20efa734187f93d00c402ddbb491df277f0a2aa73f0b48"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.681.0/aos-linux-amd64"
      sha256 "e3b962c2a5e534e2a94e16e25c78d1e24c7544a4241842f7d912ba9fc1db00ce"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.681.0/aoscompose-linux-amd64"
        sha256 "e3b962c2a5e534e2a94e16e25c78d1e24c7544a4241842f7d912ba9fc1db00ce"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.681.0/aosguard-linux-amd64"
        sha256 "637844a526210ba959acd2c7593d460d9992a007038aa663e9ca701be0f4be91"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.681.0/aterm-linux-amd64"
        sha256 "aad1b674d0efc5cbff5603ea38a301c1d84a1eb9fe85f4ef34c060c379d910b3"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.681.0/aos-linux-arm64"
      sha256 "616ef02125d399c7c3aa2bdba581cc784c2690f3c10033045e95f3e4d4a976c3"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.681.0/aoscompose-linux-arm64"
        sha256 "616ef02125d399c7c3aa2bdba581cc784c2690f3c10033045e95f3e4d4a976c3"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.681.0/aosguard-linux-arm64"
        sha256 "52884782359c775d082f547d5be1e47f2d460aab80278d40223ff29010df9e0c"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.681.0/aterm-linux-arm64"
        sha256 "077514d10b19eb141cadcd9c430bc92303bb4e94bdf2f13aa201203de7da9f56"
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
