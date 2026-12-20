class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1049.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1049.0/aos-darwin-arm64"
    sha256 "4142c5df18c28c19880af10a44055f925893660820d7021c650032ed3749bf28"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1049.0/aoscompose-darwin-arm64"
      sha256 "4142c5df18c28c19880af10a44055f925893660820d7021c650032ed3749bf28"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1049.0/aosguard-darwin-arm64"
      sha256 "71b47fbb2782d8f2272225ca3099fbfa234d14f99d3b70f9bb69ecdbad818b33"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1049.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "e021a5ce400e4f627aa3551a16126a03ad4f7526171d4a3d24660a4d3acf5011"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1049.0/aos-linux-amd64"
      sha256 "5342986fcb120af29689b5f88156280941c665782dbd9fd42db66639d68cf741"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1049.0/aoscompose-linux-amd64"
        sha256 "5342986fcb120af29689b5f88156280941c665782dbd9fd42db66639d68cf741"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1049.0/aosguard-linux-amd64"
        sha256 "e5fa48fa60f9e85ae40745df3d5e6de87c018e932a149d7773c7109a565bf5c1"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1049.0/treehouse-linux-amd64"
        sha256 "aea5ae3be1c7d2b754aa139341321e658c96648baf59255d8f669fbc2d3872c3"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1049.0/aos-linux-arm64"
      sha256 "339e75e7c5b25aa213dc19476f6f6c3e3baea1263629aea5a3c010d9070912c8"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1049.0/aoscompose-linux-arm64"
        sha256 "339e75e7c5b25aa213dc19476f6f6c3e3baea1263629aea5a3c010d9070912c8"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1049.0/aosguard-linux-arm64"
        sha256 "b4d23eb986a03ee3899c4280676574c10696a5079928ef37082ecbf53a9c7df1"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1049.0/treehouse-linux-arm64"
        sha256 "49bcd4f4e3f6791a75273740af61c212383e33e1d92543c8dd9811abc5ff2006"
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
