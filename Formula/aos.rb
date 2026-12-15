class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.952.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.952.0/aos-darwin-arm64"
    sha256 "b123753b039251e174fbc4bcacf4de9a82248d8615d842c071c7656d3e9fd553"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.952.0/aoscompose-darwin-arm64"
      sha256 "b123753b039251e174fbc4bcacf4de9a82248d8615d842c071c7656d3e9fd553"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.952.0/aosguard-darwin-arm64"
      sha256 "acc696ee4d0f1ab9860a4b4d239f49a8da8e96946e99179869f74196cade9ca6"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.952.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "8efb669a7ee2acb256640c47621a87c530f6e2e192af9e1ff2ff69336cac9948"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.952.0/aos-linux-amd64"
      sha256 "6d8cd643b1ff830cef144beb62aba4a28d2aba6b438831150b4fe00828cecc89"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.952.0/aoscompose-linux-amd64"
        sha256 "6d8cd643b1ff830cef144beb62aba4a28d2aba6b438831150b4fe00828cecc89"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.952.0/aosguard-linux-amd64"
        sha256 "ffc3c092f098165aa0baac7b9b2927dd0b0e254a6a2dff236a5b585785555a3f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.952.0/treehouse-linux-amd64"
        sha256 "1554b7c1cc35a175370efc35a67cd94b9c86d6f03943732aea40d942e9e8860b"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.952.0/aos-linux-arm64"
      sha256 "6dfa1892587a674df15cc852de7718da0476dad2c1ad5fb089fcba98274f00a3"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.952.0/aoscompose-linux-arm64"
        sha256 "6dfa1892587a674df15cc852de7718da0476dad2c1ad5fb089fcba98274f00a3"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.952.0/aosguard-linux-arm64"
        sha256 "cfbc365afcb59432a7d5d4d203aa085d994c8fdf7376849792a852e9932c8a84"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.952.0/treehouse-linux-arm64"
        sha256 "21fd55a3b6d7d7d9e21f8f4a945fd4e9e652d32ae702ab6bdc78eabddcb8f7db"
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
