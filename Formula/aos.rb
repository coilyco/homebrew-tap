class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.707.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.707.0/aos-darwin-arm64"
    sha256 "7cbc863fcc4dde49b9c62153af15131f9d409d0bc74f59985b92f36f197b956b"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.707.0/aoscompose-darwin-arm64"
      sha256 "7cbc863fcc4dde49b9c62153af15131f9d409d0bc74f59985b92f36f197b956b"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.707.0/aosguard-darwin-arm64"
      sha256 "6b45508b548a05993bfca7824a0feb00ea55d031a76d6cb600749a6973278140"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.707.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "62022a11634795a08f2884ff776fbf7b6172055c63ec1870d2d6f26817d40ccb"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.707.0/aos-linux-amd64"
      sha256 "de437eb2c681bbe86ce663f2b0700c336fe77c17b1fe6ea71bf12a7aced46601"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.707.0/aoscompose-linux-amd64"
        sha256 "de437eb2c681bbe86ce663f2b0700c336fe77c17b1fe6ea71bf12a7aced46601"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.707.0/aosguard-linux-amd64"
        sha256 "ce678c3c85ab5c65bfe151f64313e007024fb47a2cef610937b6e81ff21c33f6"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.707.0/treehouse-linux-amd64"
        sha256 "92fed2c636f22061cb2fd1a969168ae6c7656dfdb980a8d16f360faae288c204"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.707.0/aos-linux-arm64"
      sha256 "bf5a4df67173bc0857b6745d39bfb8b5e161e3c7c1a0c6ba73eb73495e609824"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.707.0/aoscompose-linux-arm64"
        sha256 "bf5a4df67173bc0857b6745d39bfb8b5e161e3c7c1a0c6ba73eb73495e609824"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.707.0/aosguard-linux-arm64"
        sha256 "228e79d3e16184f88dfceb2f15adf0571de0f784ff73093dc5814062ba06a404"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.707.0/treehouse-linux-arm64"
        sha256 "024a95a7560c18f1ca71f176f97ab89c0a0eb065dc2fc9627abd842a1975e5ab"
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
