class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.881.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.881.0/aos-darwin-arm64"
    sha256 "dd73e984e385c8a373c2dcbff51f881b76db9dbcad6d3b0b3a1195d2cadb80c3"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.881.0/aoscompose-darwin-arm64"
      sha256 "dd73e984e385c8a373c2dcbff51f881b76db9dbcad6d3b0b3a1195d2cadb80c3"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.881.0/aosguard-darwin-arm64"
      sha256 "6b6780e083742f171ccc5ae8d9e02895f2b7167bcce7c68a9696affb9ba7bec9"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.881.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "58814019cca01b4ea9f8b935577b27b4dfad0c1df1f595356931f958037c0511"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.881.0/aos-linux-amd64"
      sha256 "2b4ded545f7fd037b9b48eb6d90290282e6c702e087bfa356cd5875de01a3757"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.881.0/aoscompose-linux-amd64"
        sha256 "2b4ded545f7fd037b9b48eb6d90290282e6c702e087bfa356cd5875de01a3757"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.881.0/aosguard-linux-amd64"
        sha256 "d4943b82bcc3f157d4f6fc97db0aff68e57e04cf797822aeb4c99248e3ef1e29"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.881.0/treehouse-linux-amd64"
        sha256 "a58a24bdc3bd1ab7a305ff37dfc89f6f13d8eaf2d45b749a9d53d8d72f8b84c2"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.881.0/aos-linux-arm64"
      sha256 "1cbab97ed5933b6eac996d3d27070ba5bb9d71fb198610641f0eba00c491c96e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.881.0/aoscompose-linux-arm64"
        sha256 "1cbab97ed5933b6eac996d3d27070ba5bb9d71fb198610641f0eba00c491c96e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.881.0/aosguard-linux-arm64"
        sha256 "9dfba1ad8720672c657ddc1fe254e5022a19da2cbdd146c16c20c2e321fbc114"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.881.0/treehouse-linux-arm64"
        sha256 "e38ace7823a5f8816691dfc5bee84742eab9541218e493a0c323a0df3644a9e1"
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
