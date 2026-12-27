class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1113.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1113.0/aos-darwin-arm64"
    sha256 "62b939fb168b9597df41992c9a6e3fefaf87e81a48a2f9e5d579f56c88607ae6"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1113.0/aoscompose-darwin-arm64"
      sha256 "62b939fb168b9597df41992c9a6e3fefaf87e81a48a2f9e5d579f56c88607ae6"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1113.0/aosguard-darwin-arm64"
      sha256 "83e107616c1c05bb7f91b18a28bcfdf5070d94af75a3502d5a96081e060ac297"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1113.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "dc62aaa01324cd4318c125222a2e04f89da48c51b11a4a20e4a269702641892e"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1113.0/aos-linux-amd64"
      sha256 "2ea1e1bae2449caaf9acf3236e35171c7a21c47e5572605a114006e58ba03da0"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1113.0/aoscompose-linux-amd64"
        sha256 "2ea1e1bae2449caaf9acf3236e35171c7a21c47e5572605a114006e58ba03da0"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1113.0/aosguard-linux-amd64"
        sha256 "0ffaf79c5e3cc6c339138d251f4a1617176dece6665d53a6b0d5ce081610ea3d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1113.0/treehouse-linux-amd64"
        sha256 "b6c0c8215d1bead93930d408e0a22aef9deae3417083c3f2c87bcb8896fdab59"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1113.0/aos-linux-arm64"
      sha256 "0a3b94c6d700f74f84e940a9d0d45f50fa775b41c774d1cdb71ec7ba7a1af317"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1113.0/aoscompose-linux-arm64"
        sha256 "0a3b94c6d700f74f84e940a9d0d45f50fa775b41c774d1cdb71ec7ba7a1af317"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1113.0/aosguard-linux-arm64"
        sha256 "4de6bc8107857a3abc0e4e2a3d73d73244d0420ceef95f1bf6d5b0352b8c526f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1113.0/treehouse-linux-arm64"
        sha256 "48f943736acb30ffd7c1236099198ee01eefbb4f16f2d28d391da2cc862b8c58"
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
