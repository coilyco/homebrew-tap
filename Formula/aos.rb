class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.724.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.724.0/aos-darwin-arm64"
    sha256 "cc913892fd482765d829b174dce14c7c434939d94a79d429e6c435aeba49c033"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.724.0/aoscompose-darwin-arm64"
      sha256 "cc913892fd482765d829b174dce14c7c434939d94a79d429e6c435aeba49c033"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.724.0/aosguard-darwin-arm64"
      sha256 "a25909ca9134f5fe4da55b493ab278aafaf6bd920144b9c246144f6a874d8284"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.724.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "925ed144f7c1d9df9dcf155117c823437bfff559051677403951899ccc059d77"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.724.0/aos-linux-amd64"
      sha256 "e6e80a6ec625a1de0490afd3a37dc652c17e103c18b68b4fa826d35e978e18c9"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.724.0/aoscompose-linux-amd64"
        sha256 "e6e80a6ec625a1de0490afd3a37dc652c17e103c18b68b4fa826d35e978e18c9"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.724.0/aosguard-linux-amd64"
        sha256 "9e9a8cdf280cd51f7da22eb9d43f0471e578a88b5aed378178416e395458775b"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.724.0/treehouse-linux-amd64"
        sha256 "2807c47c63337c7fc9dbe49502dd810aeb4109bc1465b20f0c5c0efdf2eff575"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.724.0/aos-linux-arm64"
      sha256 "6c30644c2090d5d6a4bac8fb99f5e8506575d4910cbb9d5b8fa9c7f6096546a5"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.724.0/aoscompose-linux-arm64"
        sha256 "6c30644c2090d5d6a4bac8fb99f5e8506575d4910cbb9d5b8fa9c7f6096546a5"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.724.0/aosguard-linux-arm64"
        sha256 "b830bd6766d7bc982ff928f72f3d346c82e6f97bf43934b57c9fbd7435132898"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.724.0/treehouse-linux-arm64"
        sha256 "c435f43b895de8a164c1f4df52c1698b80243a8bb1ae84856c76c7c3dbb55b63"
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
