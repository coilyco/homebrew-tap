class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.965.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.965.0/aos-darwin-arm64"
    sha256 "b28e5effa946c149477cc3dd8b84a564a5e21d19038d44d21820e8baaf04d13a"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.965.0/aoscompose-darwin-arm64"
      sha256 "b28e5effa946c149477cc3dd8b84a564a5e21d19038d44d21820e8baaf04d13a"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.965.0/aosguard-darwin-arm64"
      sha256 "3565e2a7a8159198d75fcc1d1f67e9ddcd203b302e1ae0a29396d715316c7721"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.965.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "6ae420879a2d5ee975df302d3536811a0149691782d91bc559c2950f78a147ef"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.965.0/aos-linux-amd64"
      sha256 "5ff1e6cfd5957634f445f5399719b5bdf76fe117054592d34c98a51d10ec4323"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.965.0/aoscompose-linux-amd64"
        sha256 "5ff1e6cfd5957634f445f5399719b5bdf76fe117054592d34c98a51d10ec4323"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.965.0/aosguard-linux-amd64"
        sha256 "5e093df76e8f43c12742121872d66e36955ee590206a86e59f76e6b73bc5f8a9"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.965.0/treehouse-linux-amd64"
        sha256 "e9bfcb5501f138d46865532017ea26094357d8741388d9959fc2b0a9b91cbf22"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.965.0/aos-linux-arm64"
      sha256 "a187d8186dea29895ed0d997969de949adfe816c81e9ea6acfdc8376b89e4207"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.965.0/aoscompose-linux-arm64"
        sha256 "a187d8186dea29895ed0d997969de949adfe816c81e9ea6acfdc8376b89e4207"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.965.0/aosguard-linux-arm64"
        sha256 "890f7c16ef65bc5bb689396d6ffc18d57ddd37ca49c4cdf00a4fd42dab81bb53"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.965.0/treehouse-linux-arm64"
        sha256 "c900e4e0ea42ace49ab3aaab77c6a77e50b99acf85dee1bf1c0ee63b0f1c042d"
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
