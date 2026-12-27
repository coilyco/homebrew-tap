class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1103.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1103.0/aos-darwin-arm64"
    sha256 "b110a8709ab459850cad4022733bcaeb30063a0c7206043cd197011588346d18"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1103.0/aoscompose-darwin-arm64"
      sha256 "b110a8709ab459850cad4022733bcaeb30063a0c7206043cd197011588346d18"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1103.0/aosguard-darwin-arm64"
      sha256 "83df2af5b8a98603b3379c68d0c4eceee7b7ab6bed1a8358446f35b440a9baf8"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1103.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "044c83618143a655a000de4afba2243d9b73093833784a88b1c202b1c9b464ec"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1103.0/aos-linux-amd64"
      sha256 "b1e3b4e80412ddd74df4c13653546513ea8afbc27d43b19e257776035b80e3b3"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1103.0/aoscompose-linux-amd64"
        sha256 "b1e3b4e80412ddd74df4c13653546513ea8afbc27d43b19e257776035b80e3b3"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1103.0/aosguard-linux-amd64"
        sha256 "9a92a87e05b98f4428d4346117c8da1a1eff7f8ae67f38196181d94c20e73583"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1103.0/treehouse-linux-amd64"
        sha256 "7afea998e89d83449fb556ca067583d867a0e89d1af892de33ad096944780e0d"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1103.0/aos-linux-arm64"
      sha256 "0bbae82e0bf6c3485b1340784ec083f13a0e172e365fd1c196b9788bc1b1499d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1103.0/aoscompose-linux-arm64"
        sha256 "0bbae82e0bf6c3485b1340784ec083f13a0e172e365fd1c196b9788bc1b1499d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1103.0/aosguard-linux-arm64"
        sha256 "da0aa7e68a2156f1228f474a04549660e3043b68cb0596f83c49e10b259ab4a3"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1103.0/treehouse-linux-arm64"
        sha256 "22eb89ed0761f249e35951be9c8a58294b93973edab8eb0fd6a8deefc9d08096"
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
