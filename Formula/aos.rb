class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.704.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.704.0/aos-darwin-arm64"
    sha256 "d949e6ce162320a005f24c4ae27f4c32fe039c41ff850e9e04677ba2cd6c7fdf"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.704.0/aoscompose-darwin-arm64"
      sha256 "d949e6ce162320a005f24c4ae27f4c32fe039c41ff850e9e04677ba2cd6c7fdf"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.704.0/aosguard-darwin-arm64"
      sha256 "15df4f2bb50caaa9f5d5eac302f81839a7fafe16645d3785058d8ac7ac2947f2"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.704.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "fb4af7a3205d8ab03f4871f65515e7573e6395dc329944ce5ad1f7925cd54836"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.704.0/aos-linux-amd64"
      sha256 "fde4a08b24c1df1cb3880ebd533be24245a03b120b22e26a4743ed8c6d19414b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.704.0/aoscompose-linux-amd64"
        sha256 "fde4a08b24c1df1cb3880ebd533be24245a03b120b22e26a4743ed8c6d19414b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.704.0/aosguard-linux-amd64"
        sha256 "f6fd84fd5b95b7437520d51e908219d6979e0222c5b852aef535521c59a559ca"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.704.0/treehouse-linux-amd64"
        sha256 "af85fe34d2aaedad1a4e93138a917f43692b853b0e01816b949b35e98df99df8"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.704.0/aos-linux-arm64"
      sha256 "b8c970f4c443c5845cfa5361c1935edd4d81b3251d01054c12a9b331ec61b361"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.704.0/aoscompose-linux-arm64"
        sha256 "b8c970f4c443c5845cfa5361c1935edd4d81b3251d01054c12a9b331ec61b361"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.704.0/aosguard-linux-arm64"
        sha256 "a48ae92038dd1919a0a4f03bb0827fa05a60c82fb1a7004e444edea195ebf73c"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.704.0/treehouse-linux-arm64"
        sha256 "e227ceb85e749d4a01cf17d4196e351f81885c28832a35a22565ca154b7005b8"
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
