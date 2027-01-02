class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1208.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1208.0/aos-darwin-arm64"
    sha256 "957e12eae33995503e06beac9324685e78bd35d165371b0b282e54805af88dfb"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1208.0/aoscompose-darwin-arm64"
      sha256 "957e12eae33995503e06beac9324685e78bd35d165371b0b282e54805af88dfb"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1208.0/aosguard-darwin-arm64"
      sha256 "23692398681dc24ed59e1efcfb1e6c011c52ba9384b71b1cc442821fbf561b34"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1208.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "ae1e5cba41040291c9174f50c28400f69c3cd95624b12e6c3ccacf074b8f795d"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1208.0/aos-linux-amd64"
      sha256 "e9a004b7044ad72bf7ea48dcfe51600717807e2ea30747765082bc4203b6de58"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1208.0/aoscompose-linux-amd64"
        sha256 "e9a004b7044ad72bf7ea48dcfe51600717807e2ea30747765082bc4203b6de58"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1208.0/aosguard-linux-amd64"
        sha256 "7383f7f7660cfdf061da3fe35bd6ddfad48290425659e24471376b930dc4c88d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1208.0/treehouse-linux-amd64"
        sha256 "6a41b1d1e2c34fdb9c4ec2c876ac9e66f6679992aa2de83cf9713f24f68a5d45"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1208.0/aos-linux-arm64"
      sha256 "f78d0051c6f1ab0f07f6d6a25de367bdddf891746a27bb1bee13419d3e59fb74"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1208.0/aoscompose-linux-arm64"
        sha256 "f78d0051c6f1ab0f07f6d6a25de367bdddf891746a27bb1bee13419d3e59fb74"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1208.0/aosguard-linux-arm64"
        sha256 "3b0d98873a8578309eb963f7af0ec9793d960bfcefca45f9a0c75dbbebff758e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1208.0/treehouse-linux-arm64"
        sha256 "ed340ee12420377c2ca8e509613907264042eb5b273d122a6fe0905cfb489dec"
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
