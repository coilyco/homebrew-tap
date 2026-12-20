class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.988.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.988.0/aos-darwin-arm64"
    sha256 "8e656282806e8f36246c1eb8ba9bcd24f45aee6b677a011f336eb47456ccf10e"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.988.0/aoscompose-darwin-arm64"
      sha256 "8e656282806e8f36246c1eb8ba9bcd24f45aee6b677a011f336eb47456ccf10e"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.988.0/aosguard-darwin-arm64"
      sha256 "c5ba5e4106170877419fd026a77ef1c5f0193ca94011535f83919ca7cf171636"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.988.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "9360ecc63d9c63c09abfd8afe90e6bb8f4f33eabd868c8f6dba10775fb242137"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.988.0/aos-linux-amd64"
      sha256 "d9e2306f9606c179587a99f13c7c94711dd1e39f25c1bf558cb1bb50b9320510"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.988.0/aoscompose-linux-amd64"
        sha256 "d9e2306f9606c179587a99f13c7c94711dd1e39f25c1bf558cb1bb50b9320510"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.988.0/aosguard-linux-amd64"
        sha256 "fcf726c0751d2eefda609c4d40e6d556e179275e9caa05f291a37538864568de"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.988.0/treehouse-linux-amd64"
        sha256 "8034df28af2808a21a16cd4495c42c063c5d8b3a030d8da114c25bade16e9d8b"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.988.0/aos-linux-arm64"
      sha256 "2aaf681b0dba82b00d8ab3c871521c0ccd55a0ab9ec014bae3b9c2bbf934d8e9"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.988.0/aoscompose-linux-arm64"
        sha256 "2aaf681b0dba82b00d8ab3c871521c0ccd55a0ab9ec014bae3b9c2bbf934d8e9"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.988.0/aosguard-linux-arm64"
        sha256 "691dcc3c727ed8fc3b49ffbbd526fd2bb388ce3bb8b45ec0a4d243a77d45a100"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.988.0/treehouse-linux-arm64"
        sha256 "88c560bc7bfea1cb98948369fb5747f89002f67963bdbcab3e7f2af45849480d"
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
