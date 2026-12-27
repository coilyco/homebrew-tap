class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1100.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1100.0/aos-darwin-arm64"
    sha256 "5067cfc6a4b8cc9d71f01230ec117e719047194710fae3a7cf51df897b66886a"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1100.0/aoscompose-darwin-arm64"
      sha256 "5067cfc6a4b8cc9d71f01230ec117e719047194710fae3a7cf51df897b66886a"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1100.0/aosguard-darwin-arm64"
      sha256 "44d77b31a0bd6d9d74b6760da7de5a50ab5f15eeac6d710e053b6af5bb8d726a"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1100.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "512cb2495fd0a079243a6e51cf3d3de62a5d5f6f5c8ae9a45d564db58c9f6c35"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1100.0/aos-linux-amd64"
      sha256 "e653e49c814938b38c8a1883e098664a04413b7e10227d6b02192209a2ca3a79"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1100.0/aoscompose-linux-amd64"
        sha256 "e653e49c814938b38c8a1883e098664a04413b7e10227d6b02192209a2ca3a79"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1100.0/aosguard-linux-amd64"
        sha256 "ae7a65d49ed3d9fc634b2c1c81532e6eda15161fee36d388c41c48efcf4c01be"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1100.0/treehouse-linux-amd64"
        sha256 "583fca79c8429a8a3e2ae4ee997c647ebfb6faef8bf254fd79358324d138c0d9"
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
