class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1047.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1047.0/aos-darwin-arm64"
    sha256 "875bc826518785bd89f8f67bc9b93fd1745e0b8d2e872b232cd07487cac2e46c"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1047.0/aoscompose-darwin-arm64"
      sha256 "875bc826518785bd89f8f67bc9b93fd1745e0b8d2e872b232cd07487cac2e46c"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1047.0/aosguard-darwin-arm64"
      sha256 "e561bda093c0b7f5ad1200c51c07bdb3607a881f6da422f2cb773f8dbde7e2c1"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1047.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "ed4bb5363d20aee351e172b9125421a54a9a9358e816b041eb8ceb521f04ef87"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1047.0/aos-linux-amd64"
      sha256 "ebdf7ba7d294727538feffd6cda1de3bd545e2f7838142b9659fdbb1e3ad2dd2"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1047.0/aoscompose-linux-amd64"
        sha256 "ebdf7ba7d294727538feffd6cda1de3bd545e2f7838142b9659fdbb1e3ad2dd2"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1047.0/aosguard-linux-amd64"
        sha256 "9345a6b942b8beceb674d496e98cce280734254cb45aa1e3def8d4ccb8e496e7"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1047.0/treehouse-linux-amd64"
        sha256 "e0dd57f08ecad9c2cdb9aa1a44a6c666c373570ded9547c08b28108242773a1b"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1047.0/aos-linux-arm64"
      sha256 "1a23943ce6831a8b4d6b7020b539ff571b907d2a694a9838f054d70941fdde51"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1047.0/aoscompose-linux-arm64"
        sha256 "1a23943ce6831a8b4d6b7020b539ff571b907d2a694a9838f054d70941fdde51"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1047.0/aosguard-linux-arm64"
        sha256 "00acf26ff13fe23adcb6aaa611e1b78882dff2792fe3a8e055a27c77561c98e4"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1047.0/treehouse-linux-arm64"
        sha256 "d7bc8cd8f9a8da3bfd429272469ffdebbca39129113baf9a04cd5f3e3d206304"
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
