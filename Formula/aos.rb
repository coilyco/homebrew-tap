class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1024.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1024.0/aos-darwin-arm64"
    sha256 "8443559049a4e871f1e86f4fcea1ec10b66d50034de837f13016cff405fe9f12"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1024.0/aoscompose-darwin-arm64"
      sha256 "8443559049a4e871f1e86f4fcea1ec10b66d50034de837f13016cff405fe9f12"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1024.0/aosguard-darwin-arm64"
      sha256 "35282632837be4bb38749aad2d8a0448f48ff1c86cb326b73d90218d26e4ef70"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1024.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "5dd734e750d739150cdadad6737b954056e6be9bb0733b7e221aff78a1c82212"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1024.0/aos-linux-amd64"
      sha256 "9b4405620eda3bbecfee5902fc504df401dd3dc930c6216356bd53286b32bc4c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1024.0/aoscompose-linux-amd64"
        sha256 "9b4405620eda3bbecfee5902fc504df401dd3dc930c6216356bd53286b32bc4c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1024.0/aosguard-linux-amd64"
        sha256 "96935ecf38cba2b33044a86ba8d782162024f248fc9850ffcc4ae8f46e273b27"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1024.0/treehouse-linux-amd64"
        sha256 "9b6fbb4b0a28fee4d8103320a12a13a70db0726ae5f676a7e50edd0093763497"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1024.0/aos-linux-arm64"
      sha256 "e8eb59c87f1ee81b9ba798bfe3b8c7d98c90e60a27e3ced64e21fc4e721d9239"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1024.0/aoscompose-linux-arm64"
        sha256 "e8eb59c87f1ee81b9ba798bfe3b8c7d98c90e60a27e3ced64e21fc4e721d9239"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1024.0/aosguard-linux-arm64"
        sha256 "7ef151ecd330fea404008aa7ea35062eaed5ee24f1f1bc5e26d3e2e085c32222"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1024.0/treehouse-linux-arm64"
        sha256 "4e8a79d3f3f8854eb92a246dbda3c198e524601715bf603abb3d5eaa73b89e6e"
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
