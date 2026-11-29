class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.685.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.685.0/aos-darwin-arm64"
    sha256 "b9e321c08d7efe01f63bdca4f41c68ae8bb43c58a1596d55021fc1f94cd228eb"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.685.0/aoscompose-darwin-arm64"
      sha256 "b9e321c08d7efe01f63bdca4f41c68ae8bb43c58a1596d55021fc1f94cd228eb"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.685.0/aosguard-darwin-arm64"
      sha256 "e1fd31b89d0a52e4e5197ef8facef32cda427104a925e720ee6de0ff66a81441"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.685.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "98749521825c8893fd1dc91e7ab2d519e84c97fd33de31a31b208d743a8f30f1"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.685.0/aos-linux-amd64"
      sha256 "18cf51351fc6e1565b74507c813dc5804d0b15204a017f767b9be6dfadf24a02"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.685.0/aoscompose-linux-amd64"
        sha256 "18cf51351fc6e1565b74507c813dc5804d0b15204a017f767b9be6dfadf24a02"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.685.0/aosguard-linux-amd64"
        sha256 "612463ae0e247e0f312ec32605f2496259b295dd7ff67fe58b4937d350da15d6"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.685.0/aterm-linux-amd64"
        sha256 "6b865e14d005da42894e89bc698d49ffb8ebf8ba774be958d3a680c03dc1e9b7"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.685.0/aos-linux-arm64"
      sha256 "decdb5288e7d375227ab5b84a87e771687f5a63cd1ef360e062de0d69408e388"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.685.0/aoscompose-linux-arm64"
        sha256 "decdb5288e7d375227ab5b84a87e771687f5a63cd1ef360e062de0d69408e388"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.685.0/aosguard-linux-arm64"
        sha256 "b170106456c1f156ff6499a66904b9f7c1287d79480c0fa4a261d6847d1a5b8d"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.685.0/aterm-linux-arm64"
        sha256 "5682ef55ddac02a2b8f997c7704bfc567bdc0ff5e677213b2cae72958bf4d661"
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
