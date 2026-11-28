class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.670.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.670.0/aos-darwin-arm64"
    sha256 "1775da951c69aa01f528593937b5c374adef2d9c014128612475f70a496b8488"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.670.0/aoscompose-darwin-arm64"
      sha256 "1775da951c69aa01f528593937b5c374adef2d9c014128612475f70a496b8488"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.670.0/aosguard-darwin-arm64"
      sha256 "d2b1c4b1ae85d8bca573863e239fea9aba0acff4a40b3822a73e15123a651130"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.670.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "cc647d90a3b138c4119029b327b7f3ffce2baa16f2dbd6d265101cae83565a9d"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.670.0/aos-linux-amd64"
      sha256 "0c026985f4f86d8eca765e1aa1b54d2c9f9f05c3c47b03461213420cf7f52301"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.670.0/aoscompose-linux-amd64"
        sha256 "0c026985f4f86d8eca765e1aa1b54d2c9f9f05c3c47b03461213420cf7f52301"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.670.0/aosguard-linux-amd64"
        sha256 "56220c10fe685b040a1aea6eca49e481f49180569f4146f3024355d95de8d41e"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.670.0/aterm-linux-amd64"
        sha256 "d90e7d387abd85a8f8217c1b6144244bd78c5f37f40ef4ba556409a22b7a53c0"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.670.0/aos-linux-arm64"
      sha256 "0546f4561102681b37d2ce88e6ffc468705116d0afd952556ecf09ce2516021b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.670.0/aoscompose-linux-arm64"
        sha256 "0546f4561102681b37d2ce88e6ffc468705116d0afd952556ecf09ce2516021b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.670.0/aosguard-linux-arm64"
        sha256 "84608d027e5ec2f83edcbf55594f3832e131228f8a5d9170f3fd0c9c80f86ca3"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.670.0/aterm-linux-arm64"
        sha256 "b96e7355492bf407ac45ac156f1d29564f0840a4048b27475393a9d1ac26ff1f"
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
