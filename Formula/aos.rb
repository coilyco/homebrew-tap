class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1069.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1069.0/aos-darwin-arm64"
    sha256 "2fe0e5ecabec18187a674b04ccac6abad584d78a6c27ef40f5555ee47a87c9aa"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1069.0/aoscompose-darwin-arm64"
      sha256 "2fe0e5ecabec18187a674b04ccac6abad584d78a6c27ef40f5555ee47a87c9aa"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1069.0/aosguard-darwin-arm64"
      sha256 "d0fb701d103ee5ba3eda4807317ff3ed47a7d13eb2c8275738e0091d604df62f"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1069.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "7f8f74623d84ce74aac124294633fc986a674a37f9d5f136fc3aeb8224dce7ef"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1069.0/aos-linux-amd64"
      sha256 "469696a42f0df71a42d1b232abac8076ce30f816301cbb12a5392acec1ebc5bf"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1069.0/aoscompose-linux-amd64"
        sha256 "469696a42f0df71a42d1b232abac8076ce30f816301cbb12a5392acec1ebc5bf"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1069.0/aosguard-linux-amd64"
        sha256 "0cb815442c098f651e3dabe1f3cacc01232e2093cb91169be274ca57a19ef6a7"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1069.0/treehouse-linux-amd64"
        sha256 "9cd1f04db404f769bd610f37b66152906e92373a8ca75fdf8b4bcd3d5008c41a"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1069.0/aos-linux-arm64"
      sha256 "67b9bef195577726d1cf2087624082da0818c01a6606d1864d523a9fea9e18b4"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1069.0/aoscompose-linux-arm64"
        sha256 "67b9bef195577726d1cf2087624082da0818c01a6606d1864d523a9fea9e18b4"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1069.0/aosguard-linux-arm64"
        sha256 "69235d1040865d9164627cbd6c91ca9d34bd27e963264070b020e8f13860bbff"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1069.0/treehouse-linux-arm64"
        sha256 "45145f51905f4118b8de609a5528e88c6d2eaee5c72542073579db038230eed1"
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
