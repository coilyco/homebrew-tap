class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1009.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1009.0/aos-darwin-arm64"
    sha256 "20b07f27392cf88b3edd2feed4db37d95794d72db07849e1f7bf857fc2ff9174"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1009.0/aoscompose-darwin-arm64"
      sha256 "20b07f27392cf88b3edd2feed4db37d95794d72db07849e1f7bf857fc2ff9174"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1009.0/aosguard-darwin-arm64"
      sha256 "49bc45f320bfe1b9db85c1494f582a83c93408748aeb0d6c8d3751046945e8fd"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1009.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "f48f6145ca8de76ab6e3ed0dbd043a89bdb2e3725b87a98726a67f38d7ec40ad"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1009.0/aos-linux-amd64"
      sha256 "43a9861769431c0066046ed73bb99096ecf16fc6020198b0d74735d8204d4fc4"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1009.0/aoscompose-linux-amd64"
        sha256 "43a9861769431c0066046ed73bb99096ecf16fc6020198b0d74735d8204d4fc4"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1009.0/aosguard-linux-amd64"
        sha256 "36eca48c43db5e202fb73f845330b85a9b86e4df9c52fd83a1694de58abf95a7"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1009.0/treehouse-linux-amd64"
        sha256 "846514cd8653935e2a4a1b1d0a3be4e58aa6bb4e42fa02a23028354725a440b6"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1009.0/aos-linux-arm64"
      sha256 "ce31085b70268252957c1abac8baaab329a1fa658077a872cced124c2fcab631"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1009.0/aoscompose-linux-arm64"
        sha256 "ce31085b70268252957c1abac8baaab329a1fa658077a872cced124c2fcab631"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1009.0/aosguard-linux-arm64"
        sha256 "2613faccebebcddd75ab35ec15035aa5344811934a6f8fdc387afd31d16d6cf7"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1009.0/treehouse-linux-arm64"
        sha256 "4110ad80e60c973c66e60668962e84f04944f6a34a32c06ffb04018a9b35c387"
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
