class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.783.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.783.0/aos-darwin-arm64"
    sha256 "d81e60c5e07b19b969329af0a5da7710cecbc2a514b93fa85c7ca7ece66a646b"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.783.0/aoscompose-darwin-arm64"
      sha256 "d81e60c5e07b19b969329af0a5da7710cecbc2a514b93fa85c7ca7ece66a646b"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.783.0/aosguard-darwin-arm64"
      sha256 "b30b8b0ea325253bcf3871c6d14118907a6d9fb01d5b560fc06c432f22d8df16"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.783.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "3e135d4f973cac77d7bfbe6d4265a48625f868037edd38ae8841a6cd544e96b6"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.783.0/aos-linux-amd64"
      sha256 "289c321bc6082a049b73c51493938c61304f259bb3f8e8577600d87fd274f2ed"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.783.0/aoscompose-linux-amd64"
        sha256 "289c321bc6082a049b73c51493938c61304f259bb3f8e8577600d87fd274f2ed"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.783.0/aosguard-linux-amd64"
        sha256 "20900c0021da6fd3fe8b2f17b4324f84c88fb70da4bf595d9f8da33de402b84c"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.783.0/treehouse-linux-amd64"
        sha256 "4c9eb783c290a7f620b4f0eddccd04dffa4534fd968a35d70bdb78fcd1c5c402"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.783.0/aos-linux-arm64"
      sha256 "a7873e083027f6e89bf37a007c66c84bbac633264e05d1e08fb655e89ae3eb6b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.783.0/aoscompose-linux-arm64"
        sha256 "a7873e083027f6e89bf37a007c66c84bbac633264e05d1e08fb655e89ae3eb6b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.783.0/aosguard-linux-arm64"
        sha256 "6c838ff09e6f721028fb858d481207f685b3a417d1b5ea0185e627cfacfca118"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.783.0/treehouse-linux-arm64"
        sha256 "ff506deaa6c6b374d0217cdef3db5281e489360ae215c398ca8546aebf5039f3"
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
