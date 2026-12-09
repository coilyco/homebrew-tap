class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.802.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.802.0/aos-darwin-arm64"
    sha256 "b77b54ee787d3f7c8e028577bba1850f19bf559a711b639baca3d584767dae79"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.802.0/aoscompose-darwin-arm64"
      sha256 "b77b54ee787d3f7c8e028577bba1850f19bf559a711b639baca3d584767dae79"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.802.0/aosguard-darwin-arm64"
      sha256 "87d161acaba962e50e7fb1579f345b4270992412f7c9012bd6a8c237776d62d7"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.802.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "70a57acd7b7f665817ddca8dce783432dc06a67350d04b2f745e393f7b730ed3"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.802.0/aos-linux-amd64"
      sha256 "6026b95a180feb6586f9d2092ff1f4e8b87707887e7f6fba5fcebf1cd16390cc"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.802.0/aoscompose-linux-amd64"
        sha256 "6026b95a180feb6586f9d2092ff1f4e8b87707887e7f6fba5fcebf1cd16390cc"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.802.0/aosguard-linux-amd64"
        sha256 "f5bfdfda0c6b553006a87a43d50e904bd344fb4422f0f45e27c14a6abd0962fc"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.802.0/treehouse-linux-amd64"
        sha256 "a7ce75b76310dc84ae3c6829094affcab02dafd9c36c5506eac48013f3e90f6b"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.802.0/aos-linux-arm64"
      sha256 "a9120e05a04456a0c8ad78d31cea5fe308bafb42e6e80156f59c7400e5512ef0"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.802.0/aoscompose-linux-arm64"
        sha256 "a9120e05a04456a0c8ad78d31cea5fe308bafb42e6e80156f59c7400e5512ef0"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.802.0/aosguard-linux-arm64"
        sha256 "e4e25477ea4a071484a90b7ef31e2d0cd872148fc08bdc919dfbd4c3273f9dc5"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.802.0/treehouse-linux-arm64"
        sha256 "2a14e9f84266a7d70df700c7e90905ffcd6b2f8b152651c051fc286ea2c7aed7"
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
