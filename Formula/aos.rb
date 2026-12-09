class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.790.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.790.0/aos-darwin-arm64"
    sha256 "6bd155b929bd6326fb2803738fe303b96becc0f9c1138ec51e6ddb5fe0440cad"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.790.0/aoscompose-darwin-arm64"
      sha256 "6bd155b929bd6326fb2803738fe303b96becc0f9c1138ec51e6ddb5fe0440cad"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.790.0/aosguard-darwin-arm64"
      sha256 "a5e42a8e224c7e8ba3f58c7205c78eda54cdaa0e4008f4013b08afe9ceb8707d"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.790.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "d43c3cecfdaf1799a69ade1511e6061913d059755aae8c1a667821717f23e439"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.790.0/aos-linux-amd64"
      sha256 "caff6611e5f6b774eccb8c650fd1e1d4ba14b2243d8578dfb500a53b25aa6851"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.790.0/aoscompose-linux-amd64"
        sha256 "caff6611e5f6b774eccb8c650fd1e1d4ba14b2243d8578dfb500a53b25aa6851"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.790.0/aosguard-linux-amd64"
        sha256 "00c221566da147b716b8e9c3c54bc868e25fc9b8d184c2ee6cc5aae66a604725"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.790.0/treehouse-linux-amd64"
        sha256 "20e45e20e61e7f29d50b58dc6453335698d905d600dcacf814c9bb9af80c2ef4"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.790.0/aos-linux-arm64"
      sha256 "bf48301850c673ce00c96e31d89a777f5091c1c02ca279cf05584fd422289bb7"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.790.0/aoscompose-linux-arm64"
        sha256 "bf48301850c673ce00c96e31d89a777f5091c1c02ca279cf05584fd422289bb7"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.790.0/aosguard-linux-arm64"
        sha256 "569475eac085cc9d05706499e8d969872e0503fadfadbf0a9c358550dd5bc4b0"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.790.0/treehouse-linux-arm64"
        sha256 "b0ec13499e4c1ffdb022d5e05c0f6da548c3ee3c4c960ac8cb49e131da48cecb"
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
