class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.730.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.730.0/aos-darwin-arm64"
    sha256 "fa069ef38555478cd5d99ece550530ad26995108e7859866a074dd6a543f17a5"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.730.0/aoscompose-darwin-arm64"
      sha256 "fa069ef38555478cd5d99ece550530ad26995108e7859866a074dd6a543f17a5"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.730.0/aosguard-darwin-arm64"
      sha256 "495a462c2e0b06341af2c6e3109df40b6f7106edf5d62dbba7f35e83e40fe54e"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.730.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "751fda429658504d2088299c6dbabce282b30aa3735eb38508511740e53f9759"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.730.0/aos-linux-amd64"
      sha256 "0e0476aa1f15f61ae8352cfa79ce2b575c3de067e8c7292d82a486ec9805330c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.730.0/aoscompose-linux-amd64"
        sha256 "0e0476aa1f15f61ae8352cfa79ce2b575c3de067e8c7292d82a486ec9805330c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.730.0/aosguard-linux-amd64"
        sha256 "d6cca578924745729f2a2d7f091f32f81133c11398f60a197a968d8c1e65c0e5"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.730.0/treehouse-linux-amd64"
        sha256 "1c494dda8485d154a0bb188eab96fb9cd080f5587c95dd6750c167fbcbf066c0"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.730.0/aos-linux-arm64"
      sha256 "3e528b082f64fa6152c9cc3e955e449a1d99035735360d856f3fcd9f0db6533c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.730.0/aoscompose-linux-arm64"
        sha256 "3e528b082f64fa6152c9cc3e955e449a1d99035735360d856f3fcd9f0db6533c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.730.0/aosguard-linux-arm64"
        sha256 "25d16480423182d716f21dab97d378fbb3e6cf55d5f0e5fe76b08fabd52d6290"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.730.0/treehouse-linux-arm64"
        sha256 "eb95d003dfd1a0ef28840dcc8e32e6154468cbc8464d4d52ea253394570baff7"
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
