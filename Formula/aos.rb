class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.673.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.673.0/aos-darwin-arm64"
    sha256 "e0574ab0ab08e90056730efdd3538af7b36bd4e4a7ba93d8fa74cf6e23696d62"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.673.0/aoscompose-darwin-arm64"
      sha256 "e0574ab0ab08e90056730efdd3538af7b36bd4e4a7ba93d8fa74cf6e23696d62"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.673.0/aosguard-darwin-arm64"
      sha256 "2471fd1d6f5182702465893e9ce71c82b70129f6c23bc1375fa508ab5659f19e"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.673.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "d5b83e9ebd78bfb6d0adefbf40a71a47b7502f755db055981987692d9c777952"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.673.0/aos-linux-amd64"
      sha256 "885af525cc00683699e72cd50d84538a43cc206dacf2e84f5eff0286f6003ede"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.673.0/aoscompose-linux-amd64"
        sha256 "885af525cc00683699e72cd50d84538a43cc206dacf2e84f5eff0286f6003ede"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.673.0/aosguard-linux-amd64"
        sha256 "68c50dba6f78dd04f2a63f1295f5c3113200ba53e8aee18c9326e9795e93f38e"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.673.0/aterm-linux-amd64"
        sha256 "1b85ea65c699fd90262cb3213eef8673d91d50f770105cc8ba4d5b02b9eec8e7"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.673.0/aos-linux-arm64"
      sha256 "3c59e439415a8b55e1141dc8e74778ff374043b2b20e14170b96d3a6d46487d8"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.673.0/aoscompose-linux-arm64"
        sha256 "3c59e439415a8b55e1141dc8e74778ff374043b2b20e14170b96d3a6d46487d8"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.673.0/aosguard-linux-arm64"
        sha256 "2dc4dd5805d570044207ab5208ad72b3dc0fb3adf5207afdde428eb07477c750"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.673.0/aterm-linux-arm64"
        sha256 "5c0bcd72216e106c89f8f58330ed9ba4e2acffe5fec53066c0f7ee2748d085ea"
      end
    end
  end

  def install
    bin.install Dir["aos-*"].first => "aos"
    resource("aoscompose").stage { bin.install Dir["aoscompose-*"].first => "aoscompose" }
    bin.install_symlink bin/"aoscompose" => "aoscomposed"
    resource("aosguard").stage { bin.install Dir["aosguard-*"].first => "aosguard" }
    # macOS installs the signed bundle, whole (:nounzip) because a stage would
    # step into it, and links bin/aterm to its executable. See docs/aos-cli.md.
    if OS.mac?
      resource("aterm").stage do
        system "tar", "-xzf", Dir["*.tar.gz"].first, "-C", prefix
      end
      bin.install_symlink prefix/"Treehouse.app/Contents/MacOS/aterm"
    else
      resource("aterm").stage { bin.install Dir["aterm-*"].first => "aterm" }
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
