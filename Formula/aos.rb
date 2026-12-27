class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1068.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1068.0/aos-darwin-arm64"
    sha256 "5f941c631280fe06b8c8676b3def70c1bb67522ea6c05f3ccb6b17c8474a77d1"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1068.0/aoscompose-darwin-arm64"
      sha256 "5f941c631280fe06b8c8676b3def70c1bb67522ea6c05f3ccb6b17c8474a77d1"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1068.0/aosguard-darwin-arm64"
      sha256 "c69cd4c42f809649504999699e102832a1ecf579803169f98a58c700b5ab7f29"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1068.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "03fb50939d6d937722424664d17261cebb9943c9a27688d6866221dd13b2c543"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1068.0/aos-linux-amd64"
      sha256 "994b0ad69c3a7a077f38542a3a10bbe1a088c073ddd7270fcfad248ae70c9342"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1068.0/aoscompose-linux-amd64"
        sha256 "994b0ad69c3a7a077f38542a3a10bbe1a088c073ddd7270fcfad248ae70c9342"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1068.0/aosguard-linux-amd64"
        sha256 "6b3ba585dba08793fd889db098007639be2ba0a9b056bb89d1b87040cb7580d5"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1068.0/treehouse-linux-amd64"
        sha256 "e69aa68a3ae31ab1639d2d7ff9eb56ce47ef9abe2851c025e4f25554844fd573"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1068.0/aos-linux-arm64"
      sha256 "3829eb75e744a01eaf2888d60a77682d64d3aec5941f8224dae6a905be5537a4"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1068.0/aoscompose-linux-arm64"
        sha256 "3829eb75e744a01eaf2888d60a77682d64d3aec5941f8224dae6a905be5537a4"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1068.0/aosguard-linux-arm64"
        sha256 "03d786169721966afc4c934d2439c7e93c3684547d4d8940ede2236c0c827597"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1068.0/treehouse-linux-arm64"
        sha256 "3bb4df420766179b193dbc0f061bc661ea6144e5af0aac14944359a29b0d3a2b"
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
