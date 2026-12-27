class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1082.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1082.0/aos-darwin-arm64"
    sha256 "8b0c2b73fc3a0df0bf4d00ed37db91dc1a411b4774bc8d0640440e74425b5001"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1082.0/aoscompose-darwin-arm64"
      sha256 "8b0c2b73fc3a0df0bf4d00ed37db91dc1a411b4774bc8d0640440e74425b5001"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1082.0/aosguard-darwin-arm64"
      sha256 "5df6a207a6c86461e6d633bfe9c68f9c2b61122ab11c429e3b2224af392b6fb3"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1082.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "8bf1cec2d1eb3c2b15605a6c367a2c7c2733532bc4f76c8d14f97a4d9057d758"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1082.0/aos-linux-amd64"
      sha256 "4b883bcccad05b4a0ecbec332c0fee2c473e538413b66bdf58c01579bcc17485"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1082.0/aoscompose-linux-amd64"
        sha256 "4b883bcccad05b4a0ecbec332c0fee2c473e538413b66bdf58c01579bcc17485"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1082.0/aosguard-linux-amd64"
        sha256 "48e345cc1086db2e14b2c3408350d82751ea133fcba813545b0268685528ce4b"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1082.0/treehouse-linux-amd64"
        sha256 "6a52d05fec580a3048b48c1d4941a13cbf5cf27fbcc4b3bf7efd87edac21ee22"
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
