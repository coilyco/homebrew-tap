class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.916.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.916.0/aos-darwin-arm64"
    sha256 "eaa853fd32a20546de8e540773798ec15b41cfb5c15ea50315e8bf9e087e4788"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.916.0/aoscompose-darwin-arm64"
      sha256 "eaa853fd32a20546de8e540773798ec15b41cfb5c15ea50315e8bf9e087e4788"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.916.0/aosguard-darwin-arm64"
      sha256 "ecb80ff46e6142ca6fb67d47dbc650e25b59832be1c90a82be18573b57737f61"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.916.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "809845ec5b288097ae98c671643e1221dfdc3d2cb784c08865c1a0a90a3240c4"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.916.0/aos-linux-amd64"
      sha256 "200651fad1533d2dcd6d31d1dea39fe5e1e7d1efd0e27e5b19e211758174b7b2"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.916.0/aoscompose-linux-amd64"
        sha256 "200651fad1533d2dcd6d31d1dea39fe5e1e7d1efd0e27e5b19e211758174b7b2"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.916.0/aosguard-linux-amd64"
        sha256 "af620a500bb6213872b5d6706ec22a37a7253e6eb1d7c3726faa6d5bc15ad66f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.916.0/treehouse-linux-amd64"
        sha256 "8f6b08188d38ee43a63b7ae0fd54131f499f18171d3aabd5132bdbce55a0a33a"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.916.0/aos-linux-arm64"
      sha256 "e61bfe444c5bcb114111601228eda860aa625bbfefc044789a625fa9ccfea2ce"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.916.0/aoscompose-linux-arm64"
        sha256 "e61bfe444c5bcb114111601228eda860aa625bbfefc044789a625fa9ccfea2ce"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.916.0/aosguard-linux-arm64"
        sha256 "a99052a96ff5ea645cf17a75d747eca1df6f2c041514a7d873646851468e2c49"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.916.0/treehouse-linux-arm64"
        sha256 "50fe279fd4ee43fb61bd5932237b36f598e7e0412a23fe84495db327d0f14310"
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
