class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.889.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.889.0/aos-darwin-arm64"
    sha256 "780ee15d5cbf0cbe12d7efae549bec6c639b3c716da16cce5e0aa2698aece20a"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.889.0/aoscompose-darwin-arm64"
      sha256 "780ee15d5cbf0cbe12d7efae549bec6c639b3c716da16cce5e0aa2698aece20a"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.889.0/aosguard-darwin-arm64"
      sha256 "f1c0c97dc92a77b2dd34e54f181c593183cc94c346d6eb6f87e5ec1387dff0c7"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.889.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "d5f06487b3a07076cea3b85645bbbe1fdaa51bea80fbb621bfe0b771caa9b165"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.889.0/aos-linux-amd64"
      sha256 "82c1f65e506a8dd02e71883ef17ac4abc9195d9a126f3980162159ae8cfcc591"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.889.0/aoscompose-linux-amd64"
        sha256 "82c1f65e506a8dd02e71883ef17ac4abc9195d9a126f3980162159ae8cfcc591"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.889.0/aosguard-linux-amd64"
        sha256 "3e45b5149811d381158e063608b6c4b2ccf844a8294b4f9b0f47e78fb01d359f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.889.0/treehouse-linux-amd64"
        sha256 "f297e5705747833303b3c63afa3b66bd6c328c15b7585ef9cf1d3428ce8095fb"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.889.0/aos-linux-arm64"
      sha256 "11244dba5fd39b8f7b9ffbb10cf9ca1a2fb19c504d8e12cfbadf4363f64530c5"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.889.0/aoscompose-linux-arm64"
        sha256 "11244dba5fd39b8f7b9ffbb10cf9ca1a2fb19c504d8e12cfbadf4363f64530c5"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.889.0/aosguard-linux-arm64"
        sha256 "0dd2867fe3f77a92b6b2c857c9b7c28d1b5985d40c4fd7e62f539769556a2fe0"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.889.0/treehouse-linux-arm64"
        sha256 "beb79fb4af73bfae4a7202c379c487ea3677111a05499fcfc32cbc76ab24cf67"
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
