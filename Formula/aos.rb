class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.899.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.899.0/aos-darwin-arm64"
    sha256 "431b933a87b644b7ab5c0d80874a828fcfec884049c1736180828af541ba4c29"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.899.0/aoscompose-darwin-arm64"
      sha256 "431b933a87b644b7ab5c0d80874a828fcfec884049c1736180828af541ba4c29"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.899.0/aosguard-darwin-arm64"
      sha256 "f54c541bf0aa0b5567b877f877652ac056db780a76e3259ec7f4a654ea4e5ebd"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.899.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "da8d8199249da207d51962d8e31b0b8d1cf3df36a174a53b0d5e4dcfebc84fd4"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.899.0/aos-linux-amd64"
      sha256 "b74de2058fb9b3d1a21023196f427405dce047df93326e06fd2f40e9c9f1eae4"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.899.0/aoscompose-linux-amd64"
        sha256 "b74de2058fb9b3d1a21023196f427405dce047df93326e06fd2f40e9c9f1eae4"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.899.0/aosguard-linux-amd64"
        sha256 "7a2ef7ea62ccf0a061ad62e0712d86ced4a1a0f1788b0e8651119c3267733685"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.899.0/treehouse-linux-amd64"
        sha256 "0d0a94d00b3cc10533943c1efd031bda3817a43bd0a122271df40fe6552933de"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.899.0/aos-linux-arm64"
      sha256 "86b2aa2c570066bb9f7ef1a01ef67a8199ccedda9d0b8d3fa5aa1354f911a428"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.899.0/aoscompose-linux-arm64"
        sha256 "86b2aa2c570066bb9f7ef1a01ef67a8199ccedda9d0b8d3fa5aa1354f911a428"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.899.0/aosguard-linux-arm64"
        sha256 "e551db986626d5d99268893a45ea3f48508a3fcf958538b6eefbb59c8b67c811"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.899.0/treehouse-linux-arm64"
        sha256 "dd834c5f6fc452e3749a4147af5a298d945ff9a047be4b9781a4218ec2b54860"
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
