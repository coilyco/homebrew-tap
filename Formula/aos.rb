class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1084.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1084.0/aos-darwin-arm64"
    sha256 "4956ec39ac36b6bac00b6b0a960bd75de6849ee314d539881cc95db1cee68050"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1084.0/aoscompose-darwin-arm64"
      sha256 "4956ec39ac36b6bac00b6b0a960bd75de6849ee314d539881cc95db1cee68050"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1084.0/aosguard-darwin-arm64"
      sha256 "527972e4cc812a5a473e1594c813a5db37c73b71b82d941a1eed36b51393a229"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1084.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "f87db9a2550575c9d6deea8090b94a46508a0675f6cd40e984009902b2c53144"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1084.0/aos-linux-amd64"
      sha256 "4f9db568d2df4791ad46e8e90d7a8a625bfc70efb1c2f6dc8b350e7749bb7484"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1084.0/aoscompose-linux-amd64"
        sha256 "4f9db568d2df4791ad46e8e90d7a8a625bfc70efb1c2f6dc8b350e7749bb7484"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1084.0/aosguard-linux-amd64"
        sha256 "ed740082042c139fb2bd5cc78fe8c2b794d4fbc76f25c3c59ad87b7985376efc"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1084.0/treehouse-linux-amd64"
        sha256 "aee23c5da215bf8c3c3f053807c6c9fa92bb47ba0a44638b2f07f6b3125cc117"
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
