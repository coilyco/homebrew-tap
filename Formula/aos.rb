class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.803.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.803.0/aos-darwin-arm64"
    sha256 "fc7bb0111c5912ebce8e275222b2e52101a06b3e5b0a216e198a966ee57c04d9"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.803.0/aoscompose-darwin-arm64"
      sha256 "fc7bb0111c5912ebce8e275222b2e52101a06b3e5b0a216e198a966ee57c04d9"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.803.0/aosguard-darwin-arm64"
      sha256 "6c43cb988f3391eba9dd29d83b59adfcfdbcffd2655d7d4befa7f6292143e263"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.803.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "6ca5ca723f6bd9ce62452ea712077d624bef7f091463732670bd239b53069bea"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.803.0/aos-linux-amd64"
      sha256 "095517c9b6cf7a92de7547d4f4bee213f38c63209869656ceef2284902803b03"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.803.0/aoscompose-linux-amd64"
        sha256 "095517c9b6cf7a92de7547d4f4bee213f38c63209869656ceef2284902803b03"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.803.0/aosguard-linux-amd64"
        sha256 "88c069a533ac1ae72b2e6a73e83e658e45a7aa8220e3334a64fb40968d26b205"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.803.0/treehouse-linux-amd64"
        sha256 "e3f284972a9706cf4dee7fe3f20a9c930f6107bbde01b325fc28d75c7a6e2562"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.803.0/aos-linux-arm64"
      sha256 "f89811d06ed9796159b7d96fd3d55916052487d735fc7cd9c1b5aaa9991f1d24"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.803.0/aoscompose-linux-arm64"
        sha256 "f89811d06ed9796159b7d96fd3d55916052487d735fc7cd9c1b5aaa9991f1d24"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.803.0/aosguard-linux-arm64"
        sha256 "f757d46355bbc1f0cb56500458f0e349ffc0157cf6e22c7d57e1a02fd99825f3"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.803.0/treehouse-linux-arm64"
        sha256 "0f02a9aa8a9d240be5ab5839e646a84ea47dc79ac03194cb05d9849dc83798ca"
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
