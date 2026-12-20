class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.978.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.978.0/aos-darwin-arm64"
    sha256 "e7515cfa54cb5ad5d0855dc2c5090bb4c3852b0f6aa30454dd53c60cb6a00b7f"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.978.0/aoscompose-darwin-arm64"
      sha256 "e7515cfa54cb5ad5d0855dc2c5090bb4c3852b0f6aa30454dd53c60cb6a00b7f"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.978.0/aosguard-darwin-arm64"
      sha256 "e82dca0b76ee6301da2e3ece9986a47b5ec398502846a44d6cb3621e165ca400"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.978.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "9efd0f5c7f61c487fe055328ac71d4cb47d5600c1dbd62b99dfd46910867f72a"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.978.0/aos-linux-amd64"
      sha256 "9cebc91d14a5b4ee7afcbee06c38f20e4e0061a706fe4e9b32fcf7ddf5e09a15"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.978.0/aoscompose-linux-amd64"
        sha256 "9cebc91d14a5b4ee7afcbee06c38f20e4e0061a706fe4e9b32fcf7ddf5e09a15"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.978.0/aosguard-linux-amd64"
        sha256 "2f9761994de003d25f8bc03d5dfacbda2b9f7b68e5136beec39b83e06b180871"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.978.0/treehouse-linux-amd64"
        sha256 "9a17993785219fbd706fe7a83b8c23660188be9443cfa34bdbe08bf5564c0915"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.978.0/aos-linux-arm64"
      sha256 "ae3122f459a7661220c6bd7a91c5a75c05cceae449159e7588916a353b941399"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.978.0/aoscompose-linux-arm64"
        sha256 "ae3122f459a7661220c6bd7a91c5a75c05cceae449159e7588916a353b941399"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.978.0/aosguard-linux-arm64"
        sha256 "9055714614259f4694c93a266a57af50176c69944e196c12ac200ab18565bed5"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.978.0/treehouse-linux-arm64"
        sha256 "6b9a2877a7fc184a5184b4d5ec792bbccd6c2eca0fa4ae8262f2fd09903c97dc"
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
