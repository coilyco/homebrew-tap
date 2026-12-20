class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.976.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.976.0/aos-darwin-arm64"
    sha256 "487e90c491fd3e54f29fd9cf4e6e1cd4826f3cb36dd7ff06c3e5234daf82922c"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.976.0/aoscompose-darwin-arm64"
      sha256 "487e90c491fd3e54f29fd9cf4e6e1cd4826f3cb36dd7ff06c3e5234daf82922c"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.976.0/aosguard-darwin-arm64"
      sha256 "fdd2232ca386ceb1bdcfa7791c9a32f341e7fe62d169d41de05c1bb3ae935bf5"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.976.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "0128f43eab7e581f4c39bc2c5db99396855bf839d1aec62c37dc89d15a01ad13"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.976.0/aos-linux-amd64"
      sha256 "d5a3c0d1c76989f8416c5630fc3d0cfb93867617127a2712d6790a90c08f4655"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.976.0/aoscompose-linux-amd64"
        sha256 "d5a3c0d1c76989f8416c5630fc3d0cfb93867617127a2712d6790a90c08f4655"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.976.0/aosguard-linux-amd64"
        sha256 "ff5dbb51d8ce84e286ed0025e476b6d5651e4907e9dfd3d6265e3111b551d0fc"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.976.0/treehouse-linux-amd64"
        sha256 "cf95d75b83cfd091c12a6ac77e99ad4212e0c5235ba5d2285ee6272a79f77f40"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.976.0/aos-linux-arm64"
      sha256 "5793984a9464d5f781d8f43dae870c0c7610a8a3a265698d1ff7b17b4f48e609"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.976.0/aoscompose-linux-arm64"
        sha256 "5793984a9464d5f781d8f43dae870c0c7610a8a3a265698d1ff7b17b4f48e609"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.976.0/aosguard-linux-arm64"
        sha256 "e5fe464b839ddecf80c561d6cd417cf4af9b1908d8e34a0fea17af350ca629d6"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.976.0/treehouse-linux-arm64"
        sha256 "b1910ae3781b18bbc276c6a6347bb66f342660dea726c81d434179c5e864c7fe"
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
