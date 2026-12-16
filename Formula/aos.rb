class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.969.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.969.0/aos-darwin-arm64"
    sha256 "df6a56ade360e4f4318955d42c2257cd70f2c6f4cd49197ca88ad5dcfd36c8c3"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.969.0/aoscompose-darwin-arm64"
      sha256 "df6a56ade360e4f4318955d42c2257cd70f2c6f4cd49197ca88ad5dcfd36c8c3"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.969.0/aosguard-darwin-arm64"
      sha256 "bf9332900eeed29d03e2c4b2b15ec12cabfc008d85f8feb0ba16395961c767ad"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.969.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "97d0a65ad739d4ed7ce33632f0fe32c9d8e9f88193e1ab39a52637821554c34c"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.969.0/aos-linux-amd64"
      sha256 "2a3187e36f22b7a150e075c63dd38bf961d10d7c3bbe4a1db13ec50cd12ad202"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.969.0/aoscompose-linux-amd64"
        sha256 "2a3187e36f22b7a150e075c63dd38bf961d10d7c3bbe4a1db13ec50cd12ad202"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.969.0/aosguard-linux-amd64"
        sha256 "9c9c14afa8a574fb3032c3f230f2aced0a41a787b15a6e98afe3e3e7662e61e4"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.969.0/treehouse-linux-amd64"
        sha256 "f16e8ff2b1fb930a782997ff86bd2629b611669d9c3f3f20aea9ae0acefa9920"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.969.0/aos-linux-arm64"
      sha256 "b827a43d0bf61aadd7936426484bd11b8b70b05cebdd91c7436d95c3b0c7163d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.969.0/aoscompose-linux-arm64"
        sha256 "b827a43d0bf61aadd7936426484bd11b8b70b05cebdd91c7436d95c3b0c7163d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.969.0/aosguard-linux-arm64"
        sha256 "6f75cb800d226d77bad51be0cdec484d6483d24e418be62b9c9a8d85c43c8d12"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.969.0/treehouse-linux-arm64"
        sha256 "71f29a6e209b83ffa388fa521900ffc7c88eaa61c29c26a1d35395ace88a0c5e"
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
