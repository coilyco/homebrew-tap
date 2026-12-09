class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.818.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.818.0/aos-darwin-arm64"
    sha256 "52e01c35a5344612748f45a1928163ed593d2da9eb7cd9b4288a3f5f377cba9e"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.818.0/aoscompose-darwin-arm64"
      sha256 "52e01c35a5344612748f45a1928163ed593d2da9eb7cd9b4288a3f5f377cba9e"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.818.0/aosguard-darwin-arm64"
      sha256 "9d46d331fd214b90a21763c4431fee073d5f31f0f0585c34a60302c7686a6526"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.818.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "7538d7c215505be3130cc59a20aa17f087208ada19ec607cac48cf4c3bd214be"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.818.0/aos-linux-amd64"
      sha256 "aeed97fc43a7fe8a3c2faedd155d84d10ab9b55cb69657d1a7858471ca3e49d0"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.818.0/aoscompose-linux-amd64"
        sha256 "aeed97fc43a7fe8a3c2faedd155d84d10ab9b55cb69657d1a7858471ca3e49d0"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.818.0/aosguard-linux-amd64"
        sha256 "86794db75eb61bc045c6315a3dd50d42afd3f00d24cb50221f632e43ff614095"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.818.0/treehouse-linux-amd64"
        sha256 "aaafd60d9373a9b77ef0ee832a0268eb1e22ca3d96b0c2275da52358ef773404"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.818.0/aos-linux-arm64"
      sha256 "7e706414f2a7b5e2b2d5b095308fc8143f6c7e81a170c52938d3b2c25999576b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.818.0/aoscompose-linux-arm64"
        sha256 "7e706414f2a7b5e2b2d5b095308fc8143f6c7e81a170c52938d3b2c25999576b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.818.0/aosguard-linux-arm64"
        sha256 "1be4540fc0f88f329f369f0516d9f3e9601353bce82fc0e46da2ba597145f650"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.818.0/treehouse-linux-arm64"
        sha256 "bfa53313c7f829aef9bf7621ce47ad84010153df01266d92495d8a4a0f234db2"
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
