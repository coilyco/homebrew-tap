class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.810.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.810.0/aos-darwin-arm64"
    sha256 "b3027d328dac105d94aee56fb3d6dc34a30611496699b49294bce07012fb4359"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.810.0/aoscompose-darwin-arm64"
      sha256 "b3027d328dac105d94aee56fb3d6dc34a30611496699b49294bce07012fb4359"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.810.0/aosguard-darwin-arm64"
      sha256 "ada8c27b8e182e9c442f013507918624fb577bb7d69b2c7c7c307e9d92bddcd8"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.810.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "3c83cbf3567b88478c0ba1e392e6830ed04de5a86451f6cbd4dcecc2816d9c49"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.810.0/aos-linux-amd64"
      sha256 "4cdb46409fa3249fbf9b9e544141b6172c1fc080e4b73794b16cfa07d6a69d48"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.810.0/aoscompose-linux-amd64"
        sha256 "4cdb46409fa3249fbf9b9e544141b6172c1fc080e4b73794b16cfa07d6a69d48"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.810.0/aosguard-linux-amd64"
        sha256 "32fc425ae762b94d63092bd55520c3e67884b5ee8cda3819a33ebb288193dc97"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.810.0/treehouse-linux-amd64"
        sha256 "a6bfc994d3789ae2f32ef06472e2c06d2956652d4d029ddcbc72538dbce24d73"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.810.0/aos-linux-arm64"
      sha256 "fc36865fb4f67c0e14c1964b33dbcf92970c6c414b1a20f9ff8152cb4a0ebdbd"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.810.0/aoscompose-linux-arm64"
        sha256 "fc36865fb4f67c0e14c1964b33dbcf92970c6c414b1a20f9ff8152cb4a0ebdbd"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.810.0/aosguard-linux-arm64"
        sha256 "ec9de18934fcc8e89af3799588c9bde50a3981dff45cd222a97f72e9e27fecb2"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.810.0/treehouse-linux-arm64"
        sha256 "f2ca92cd63e5ff9c843a75898028c7b0a8407a239629d8b66d117e520fd9221a"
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
