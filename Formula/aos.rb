class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.993.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.993.0/aos-darwin-arm64"
    sha256 "fc46e2a0b325002762c8e606ec18b7abdf0279c51db5eaf3cedcfe585a530b08"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.993.0/aoscompose-darwin-arm64"
      sha256 "fc46e2a0b325002762c8e606ec18b7abdf0279c51db5eaf3cedcfe585a530b08"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.993.0/aosguard-darwin-arm64"
      sha256 "86f7af4ee285a21ea51384d3afd916b63cd8cfcd2fc0e1f6da6d9d7254dca6aa"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.993.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "b8cbcaf476346c7d90b400f9b4a7d99f06d73c716dd3ae6e581089b174baa4fa"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.993.0/aos-linux-amd64"
      sha256 "79723679c62a5d45c958506f61bcb75158c4528a394385f2b4b4f10dda08a190"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.993.0/aoscompose-linux-amd64"
        sha256 "79723679c62a5d45c958506f61bcb75158c4528a394385f2b4b4f10dda08a190"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.993.0/aosguard-linux-amd64"
        sha256 "6948ec167ac01aaf776fc7620602c68ce7989354c532466ef8670611ee81e16e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.993.0/treehouse-linux-amd64"
        sha256 "6436fba99926e2bdfb4a330e4a7453dc57a5619ecf6ec23d33ffcc2b83da787b"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.993.0/aos-linux-arm64"
      sha256 "905b9be0e74d61ce46e939a0d8648d87df6df7ac90bb31fc2840501e2b2d89d6"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.993.0/aoscompose-linux-arm64"
        sha256 "905b9be0e74d61ce46e939a0d8648d87df6df7ac90bb31fc2840501e2b2d89d6"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.993.0/aosguard-linux-arm64"
        sha256 "c749e0e5132c9130c756c1c4c04b3d43d9f51114f5c4fed96cacc1a86df9e228"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.993.0/treehouse-linux-arm64"
        sha256 "bde809dcaaf844e3dde50ce4197d0d8b602625acfab6d9bb671cd7cb957934bd"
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
