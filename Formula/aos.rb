class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1026.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1026.0/aos-darwin-arm64"
    sha256 "d0812c7b3d535bae848949000d883914a01f9f094edf6ccba6e5c18b05ac19f2"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1026.0/aoscompose-darwin-arm64"
      sha256 "d0812c7b3d535bae848949000d883914a01f9f094edf6ccba6e5c18b05ac19f2"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1026.0/aosguard-darwin-arm64"
      sha256 "abc00494fa1383886aff52c60f8ac4986207ad47cdb70ceb7a34c395de7255dc"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1026.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "a0cdea649968892ea1867963633e8495a9b471c6273e76272b603865d1e18cf6"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1026.0/aos-linux-amd64"
      sha256 "9ed4efe38a88dc4f99ce40cb9e73f92cbde3eda6acca4629901b9e8c18343f49"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1026.0/aoscompose-linux-amd64"
        sha256 "9ed4efe38a88dc4f99ce40cb9e73f92cbde3eda6acca4629901b9e8c18343f49"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1026.0/aosguard-linux-amd64"
        sha256 "bdb44b446215248f8c0188bca1b711c3861091e882796f96f2e73b899a5a8d72"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1026.0/treehouse-linux-amd64"
        sha256 "4b8a8d09e850abdd88d6b9f74bbc61f15366ccd15c38618673ce1931e8b3a2a8"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1026.0/aos-linux-arm64"
      sha256 "9a2ed24e442528afcb914642617dd5bbc5f13e8c4e10f626d79e6911f0f3f884"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1026.0/aoscompose-linux-arm64"
        sha256 "9a2ed24e442528afcb914642617dd5bbc5f13e8c4e10f626d79e6911f0f3f884"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1026.0/aosguard-linux-arm64"
        sha256 "e72a6e78182127d9e9e9ee0eb9481ebafebd6e35fe584abe6cc0a5a0339a98f0"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1026.0/treehouse-linux-arm64"
        sha256 "95326481e591e2af93e7515720ca2b72fe3b087a5fc91e691cfb4e1937816301"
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
