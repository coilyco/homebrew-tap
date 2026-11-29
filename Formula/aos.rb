class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.702.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.702.0/aos-darwin-arm64"
    sha256 "62500a6968d9602527c7dc096d47ecf4e9650698fff98b8aedb006bb64ddf64d"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.702.0/aoscompose-darwin-arm64"
      sha256 "62500a6968d9602527c7dc096d47ecf4e9650698fff98b8aedb006bb64ddf64d"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.702.0/aosguard-darwin-arm64"
      sha256 "278e34248a439c9aa98798239244c1281845e5a294c855b83cead565bedcc42a"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.702.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "667b06ec97938ee2a8a2077af1cfed8184493884d6e0c8f605e1b70c60f3cbdf"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.702.0/aos-linux-amd64"
      sha256 "5fc0a201b3598bbe086e14ec4684fb68157a68b696bbdde95594d0e6498f431e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.702.0/aoscompose-linux-amd64"
        sha256 "5fc0a201b3598bbe086e14ec4684fb68157a68b696bbdde95594d0e6498f431e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.702.0/aosguard-linux-amd64"
        sha256 "5822354b1936ae8a4c3baad63359abeb4de4eefa932b21a934b9a7a8cf7f9109"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.702.0/treehouse-linux-amd64"
        sha256 "595f463c95c5072930ffcf42ae2f3cb2f46b8043fc62fc53c3c62d581e7214b9"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.702.0/aos-linux-arm64"
      sha256 "f8dad9f0732d6b88ab736a200b08bd548632bcdcb062fedfdfef58ee1f9afc3f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.702.0/aoscompose-linux-arm64"
        sha256 "f8dad9f0732d6b88ab736a200b08bd548632bcdcb062fedfdfef58ee1f9afc3f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.702.0/aosguard-linux-arm64"
        sha256 "d7fd98f165e37de95dff3e4c19ee9939477f6d9782c2a4dc3d53a1e5eabe2f5b"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.702.0/treehouse-linux-arm64"
        sha256 "94a53f08855e15ef3253bb74f1c19eb105027f444307005968c815059e6cc7d2"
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
