class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1001.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1001.0/aos-darwin-arm64"
    sha256 "5152b6c27fe7e8ddba7ca4588dcc0f10e3230c0db20405b23441498208baca8e"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1001.0/aoscompose-darwin-arm64"
      sha256 "5152b6c27fe7e8ddba7ca4588dcc0f10e3230c0db20405b23441498208baca8e"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1001.0/aosguard-darwin-arm64"
      sha256 "4225867ece7f69be9196f41d2876296e62047ebddd6eb7df7e0b342d778c6ca0"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1001.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "09bc7273962049362576bfed7d3a034c335d52d1316bb1df5adffa1a71cb1822"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1001.0/aos-linux-amd64"
      sha256 "c4c399a9d5d1df74129becf88c5f4f2ed85241c77681d48384a8eb48fac463a5"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1001.0/aoscompose-linux-amd64"
        sha256 "c4c399a9d5d1df74129becf88c5f4f2ed85241c77681d48384a8eb48fac463a5"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1001.0/aosguard-linux-amd64"
        sha256 "6cc46f3bcb121a6871ad35de7e5966d52cc5f35f170a43f2baee56393ded87e0"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1001.0/treehouse-linux-amd64"
        sha256 "1c28e75825c8c09ca56ddb28518b2d414d0666851f74feb3e0acbfee0bd07395"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1001.0/aos-linux-arm64"
      sha256 "2266526dcb4b52287ae427897cb1b63b2fc8ed633d9b9293289c101f13a63d38"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1001.0/aoscompose-linux-arm64"
        sha256 "2266526dcb4b52287ae427897cb1b63b2fc8ed633d9b9293289c101f13a63d38"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1001.0/aosguard-linux-arm64"
        sha256 "dd68c818d476ee5f9501dcd390eeb4806ae7486eb481ef1ab174723154403a76"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1001.0/treehouse-linux-arm64"
        sha256 "554a0c89048b8e2f8e9f4dbf13d2274fd7f8c83af6b6e1cb554c8917c232dd1d"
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
