class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1073.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1073.0/aos-darwin-arm64"
    sha256 "28ec563f431732501ffbbd97c556b2730a95697920d2adb37b1112e6fadb58a7"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1073.0/aoscompose-darwin-arm64"
      sha256 "28ec563f431732501ffbbd97c556b2730a95697920d2adb37b1112e6fadb58a7"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1073.0/aosguard-darwin-arm64"
      sha256 "df7d802949a7deb0292f059795056c2119725b420f0030955f84844972bcf9bd"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1073.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "4fd3d29e4c6a4711660db1fa74cd8646dd320685bddf3792e31d61cd381bff35"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1073.0/aos-linux-amd64"
      sha256 "3c022d6f28af841bc4c1ed53bf6137c6ce3e33c4ca2357f8cac8617543f6564c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1073.0/aoscompose-linux-amd64"
        sha256 "3c022d6f28af841bc4c1ed53bf6137c6ce3e33c4ca2357f8cac8617543f6564c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1073.0/aosguard-linux-amd64"
        sha256 "c1dd0700587eb460ded22f3d82d53fe9ce4c8f3168434b353c55f53c58b8e72f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1073.0/treehouse-linux-amd64"
        sha256 "9fd7be31731d572c517577314877d7b1b3051a18b09018c7966878468df67083"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1073.0/aos-linux-arm64"
      sha256 "14cee001b1f40b0f00b9587208d65420690394b010e845d2d2eb147f69d6b1cf"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1073.0/aoscompose-linux-arm64"
        sha256 "14cee001b1f40b0f00b9587208d65420690394b010e845d2d2eb147f69d6b1cf"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1073.0/aosguard-linux-arm64"
        sha256 "cdc7dce57ad868fc1b456be39bf85706164034949d0af0158b103c22ab48674b"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1073.0/treehouse-linux-arm64"
        sha256 "158514d626e68b5a7efa5c69ab041558d7053258ee3c7d8d6f8fc3955cb544f7"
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
