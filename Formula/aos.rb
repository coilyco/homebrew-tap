class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.659.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.659.0/aos-darwin-arm64"
    sha256 "ad2972a375d370985251a8ac7907a6f469c3c89929058db0d239c153e9619339"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.659.0/aoscompose-darwin-arm64"
      sha256 "ad2972a375d370985251a8ac7907a6f469c3c89929058db0d239c153e9619339"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.659.0/aosguard-darwin-arm64"
      sha256 "87bbc4be96f5df83e7e0d579f266b43ce6c02784868051865e8466e34e7543ea"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.659.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "d621d1cc17ac732f6f0ea2dc2f36a677b2a5ffd090569a1589b2bf9680419b62"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.659.0/aos-linux-amd64"
      sha256 "f0496c4670096814f3b2368729d1b5565b67229eb9acfdb6eec176756b40a22b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.659.0/aoscompose-linux-amd64"
        sha256 "f0496c4670096814f3b2368729d1b5565b67229eb9acfdb6eec176756b40a22b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.659.0/aosguard-linux-amd64"
        sha256 "ddc3e3e6588a2c9243e283c4938fce85d652028027627a68c587cec73d5a7228"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.659.0/aterm-linux-amd64"
        sha256 "cf76d0779592766d55695930b61ca91e0de8b45b3f0975f70b0acb04d45ad18a"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.659.0/aos-linux-arm64"
      sha256 "196002f1a2ab5e02ec8ee14d883f642e376e643f283b8c1a889e8bf25fd872d9"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.659.0/aoscompose-linux-arm64"
        sha256 "196002f1a2ab5e02ec8ee14d883f642e376e643f283b8c1a889e8bf25fd872d9"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.659.0/aosguard-linux-arm64"
        sha256 "619f6a1708087b510b52cfc9e4ff4024501ee0f28a6ec9b34274a9b86cb81b74"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.659.0/aterm-linux-arm64"
        sha256 "f2e111cee28d7e3a32e399e3a7c700a3f9de62158836fb262f014b031a93d961"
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
