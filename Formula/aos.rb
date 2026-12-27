class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1074.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1074.0/aos-darwin-arm64"
    sha256 "9a5b84ad4867444bbd8122862e42350be9196392e166f534dbfdbfcf53e01b70"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1074.0/aoscompose-darwin-arm64"
      sha256 "9a5b84ad4867444bbd8122862e42350be9196392e166f534dbfdbfcf53e01b70"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1074.0/aosguard-darwin-arm64"
      sha256 "04a0baa1b0d6f8643f23727d016d286d9eec3b7d292879623a85478452a84854"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1074.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "78b304ec86b1e68cb67f02a0f9bf2668dc1091bacae523c7c9a4306f5a6f0d5f"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1074.0/aos-linux-amd64"
      sha256 "719f2428d1c5f6b1a105ebffeb860ed26e963061354190f53c9bb4055951525e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1074.0/aoscompose-linux-amd64"
        sha256 "719f2428d1c5f6b1a105ebffeb860ed26e963061354190f53c9bb4055951525e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1074.0/aosguard-linux-amd64"
        sha256 "72336752af7544c123630ad56ad4db04f081b23adcfff92fa991a0f5fc5a8077"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1074.0/treehouse-linux-amd64"
        sha256 "fc8036ec7235098c9812b4d1756fd0fd61a7783098a66423b6b4626f86312d5b"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1074.0/aos-linux-arm64"
      sha256 "fec41c66c336f36912f4a903438b5ea71ee776a9d5838ebb9428042d907b973a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1074.0/aoscompose-linux-arm64"
        sha256 "fec41c66c336f36912f4a903438b5ea71ee776a9d5838ebb9428042d907b973a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1074.0/aosguard-linux-arm64"
        sha256 "cec85f2ebd4573099d1189c020f8efa3353b2ad466511be822f77d4f16a6e535"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1074.0/treehouse-linux-arm64"
        sha256 "b8a0c683fea89da3bc7e9f63060c6abee5729a876795f3f20f870556fc0f1c36"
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
