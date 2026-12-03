class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.767.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.767.0/aos-darwin-arm64"
    sha256 "7a4d961862bb846a6e848c97e5b670ba46521d2ad01e0f842c0104bd05338473"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.767.0/aoscompose-darwin-arm64"
      sha256 "7a4d961862bb846a6e848c97e5b670ba46521d2ad01e0f842c0104bd05338473"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.767.0/aosguard-darwin-arm64"
      sha256 "ace20fb7f9504055a7171c31efa2c1692fda514e04d414f2da79e941f2e09983"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.767.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "d13483e2cf8d4c5a0ffc75b0ec2e96d093ff6fcdd72e088be3765b2cdc70789a"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.767.0/aos-linux-amd64"
      sha256 "07795361e762f0ccad4a96d68255d461334b3e992eddf55f6f524074e5feec5c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.767.0/aoscompose-linux-amd64"
        sha256 "07795361e762f0ccad4a96d68255d461334b3e992eddf55f6f524074e5feec5c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.767.0/aosguard-linux-amd64"
        sha256 "28e7c51647a6f7806bf13f20bb774201676d9225110022009bb88d59b7fcc422"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.767.0/treehouse-linux-amd64"
        sha256 "d6dbb7abd6ec0b3a0349481f2d027650067a3988ac5d4d572a344be96519d7ed"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.767.0/aos-linux-arm64"
      sha256 "9eac412cda6a9a98822b80b488245a6a6eb4c54054b0fe00974ebdc2817d4f6e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.767.0/aoscompose-linux-arm64"
        sha256 "9eac412cda6a9a98822b80b488245a6a6eb4c54054b0fe00974ebdc2817d4f6e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.767.0/aosguard-linux-arm64"
        sha256 "196246b61a67d1f05eafe1a8a886b32b0d12920142b567aa26bb190fbca1d3c1"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.767.0/treehouse-linux-arm64"
        sha256 "16e9893f4a1791703fea0d721a85c920e2ab373e1e74ff22663d352eab35203d"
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
