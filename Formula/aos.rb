class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.859.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.859.0/aos-darwin-arm64"
    sha256 "60784c7bd9d82e16b15ba310244776bec437cc7a3f577b0a3656be28971a1f47"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.859.0/aoscompose-darwin-arm64"
      sha256 "60784c7bd9d82e16b15ba310244776bec437cc7a3f577b0a3656be28971a1f47"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.859.0/aosguard-darwin-arm64"
      sha256 "e3347cc2a21d4906098eeb06e9ed06d335e7cf3c47c92184dae876605b1f73d4"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.859.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "7e8c6e49e770f5569aea290f42b53a3a60cd9d928279b8d70db1ca45b947e099"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.859.0/aos-linux-amd64"
      sha256 "48c52fd338c4726f4889024398ce552e2b4d55384a837ac32693bea83f966187"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.859.0/aoscompose-linux-amd64"
        sha256 "48c52fd338c4726f4889024398ce552e2b4d55384a837ac32693bea83f966187"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.859.0/aosguard-linux-amd64"
        sha256 "5abe7f7adfbea7f22bbac489d93ca54bc503901697269480267d0f1c1c7db699"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.859.0/treehouse-linux-amd64"
        sha256 "fa4f3cf69ce3b1565f128e0811573ca0f10c8fc21da6ecaf47bdc3f898478a6a"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.859.0/aos-linux-arm64"
      sha256 "811533c662b332f64afc3b6dbbf580a4624d6221144f66d2ce038684d78e6695"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.859.0/aoscompose-linux-arm64"
        sha256 "811533c662b332f64afc3b6dbbf580a4624d6221144f66d2ce038684d78e6695"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.859.0/aosguard-linux-arm64"
        sha256 "49c848ff86c0d9841594373635f5b017108e73a36cc845097ac3089a8aa54640"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.859.0/treehouse-linux-arm64"
        sha256 "76222495057b0ea6f93f5041926607b7c19255de85ec9fe94aaa143e63d83e19"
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
