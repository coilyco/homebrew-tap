class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.971.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.971.0/aos-darwin-arm64"
    sha256 "d40956cc7155ada275c73392b71b7833c66a9fd13b3c769592f04d79f7a5db36"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.971.0/aoscompose-darwin-arm64"
      sha256 "d40956cc7155ada275c73392b71b7833c66a9fd13b3c769592f04d79f7a5db36"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.971.0/aosguard-darwin-arm64"
      sha256 "a6a077bf69cc54d54fb8cfed01f37ec4e3d2339a6af69210f3a1b67347c8becf"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.971.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "b1c625414a2c6537ec29f22938540e5cc3809bb6ad3ee6f6e8770d15edd8cd14"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.971.0/aos-linux-amd64"
      sha256 "99ee9ad1670aa8d11eb77f2b77a6ebde1a49a4d2ed72036567cdab6785fe82d0"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.971.0/aoscompose-linux-amd64"
        sha256 "99ee9ad1670aa8d11eb77f2b77a6ebde1a49a4d2ed72036567cdab6785fe82d0"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.971.0/aosguard-linux-amd64"
        sha256 "4abebb8b63350afc7009189584a52e8743eb43d4114eb55edf04c90f3154daf7"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.971.0/treehouse-linux-amd64"
        sha256 "bb6594ad82a84883de9397e542f5a074579a8bede323cb013c7946ddebbbb712"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.971.0/aos-linux-arm64"
      sha256 "40bfc49f0b33bb87e1a61aab506776d39658fb2c64030c820747c7d1bb621298"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.971.0/aoscompose-linux-arm64"
        sha256 "40bfc49f0b33bb87e1a61aab506776d39658fb2c64030c820747c7d1bb621298"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.971.0/aosguard-linux-arm64"
        sha256 "478d8fdc487dde53650185dc1462253ddd3ee85831cfe9dae73342432f95fb0f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.971.0/treehouse-linux-arm64"
        sha256 "a6c60ec89439c65a09c7717648dfc3e7e12414ce0e25ac764b2fb29dc5af7892"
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
