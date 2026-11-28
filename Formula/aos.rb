class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.674.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.674.0/aos-darwin-arm64"
    sha256 "86505be6eda58a219eeabc7b80d00c442b6d8a892024e353177060ea25224ad1"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.674.0/aoscompose-darwin-arm64"
      sha256 "86505be6eda58a219eeabc7b80d00c442b6d8a892024e353177060ea25224ad1"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.674.0/aosguard-darwin-arm64"
      sha256 "7d7f47dcb81c383bfe402bbe2e71213fa3da56d0faab4280c8709374ccaa9883"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.674.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "8b1717a9e0a963fb94bc77c69676481651f5277aa737b1bee102b503a2dabb3e"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.674.0/aos-linux-amd64"
      sha256 "0075300f1d34412d930bbcd183136c3cf679f609ce24a92aeb504a66b254f030"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.674.0/aoscompose-linux-amd64"
        sha256 "0075300f1d34412d930bbcd183136c3cf679f609ce24a92aeb504a66b254f030"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.674.0/aosguard-linux-amd64"
        sha256 "99338079a84de79630b340b22d308931e16af073f216c572b21b33292e0c14cc"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.674.0/aterm-linux-amd64"
        sha256 "3257405c269d27484e8c5947062b0e77b3a11e3e23ef22a93d99302c02558d20"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.674.0/aos-linux-arm64"
      sha256 "43128da0a1b92dc6ddb6c3858f6cef4f400efbdb120f179e59e88a84e9e5932f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.674.0/aoscompose-linux-arm64"
        sha256 "43128da0a1b92dc6ddb6c3858f6cef4f400efbdb120f179e59e88a84e9e5932f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.674.0/aosguard-linux-arm64"
        sha256 "b430bd60a2415bc020d99925e293c8705b825a72b30de76463ac2afb4221e3b5"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.674.0/aterm-linux-arm64"
        sha256 "aa16a1279b5bc1fa07fe9c61afdca16e33bf65300669fc97f42155ca0143f40a"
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
