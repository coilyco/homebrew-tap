class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1015.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1015.0/aos-darwin-arm64"
    sha256 "dcff9eb21c971cd155d7cd77ff39d0e84650e93004cba13682921cdba7c65fe6"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1015.0/aoscompose-darwin-arm64"
      sha256 "dcff9eb21c971cd155d7cd77ff39d0e84650e93004cba13682921cdba7c65fe6"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1015.0/aosguard-darwin-arm64"
      sha256 "11112b4dc437a59dea97eba6c2147dfceffa1dc0e64aa5eb3f2bfe676d53db46"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1015.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "c209972b68ce86b62507585681c804725466cbf3c202f8caf0782a9c0566033c"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1015.0/aos-linux-amd64"
      sha256 "84f5568433102580da5c805a1b410b310ef365de2505a18fea012574460999cc"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1015.0/aoscompose-linux-amd64"
        sha256 "84f5568433102580da5c805a1b410b310ef365de2505a18fea012574460999cc"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1015.0/aosguard-linux-amd64"
        sha256 "2a115e8cb92d84ce658a4e55249e2e633bc989eeda90e83e30bf52d4fd8db058"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1015.0/treehouse-linux-amd64"
        sha256 "cb19ae55f242f74ec63480ba7dfcfb5c5f6c0caf21d33a2572db15c418e3e772"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1015.0/aos-linux-arm64"
      sha256 "3a2944cc4ddbe8bc086a3b3d8db120023e9e4ed62a1913d855171c26731c2fd6"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1015.0/aoscompose-linux-arm64"
        sha256 "3a2944cc4ddbe8bc086a3b3d8db120023e9e4ed62a1913d855171c26731c2fd6"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1015.0/aosguard-linux-arm64"
        sha256 "ee3701b5fea5b227fc5dbeb42d4d4e447744bb596169f351964fcd869c6c7f8f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1015.0/treehouse-linux-arm64"
        sha256 "f0a9ef9309a85d5716f7082909faabaca5eb9a7f2d44aaf420b72a8b12869461"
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
