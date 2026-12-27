import Footer from "../components/layout/Footer";
import Navbar from "../components/layout/Navbar";
import Hero from "../components/Home/Hero";
import Starts from "../components/Home/starts";
import Programs from "../components/Home/Programs";

export default function HomePage() {
  return (
    <>
      <Navbar />
      <Hero />
      <Starts />
      <Programs/>


      <main>
        <h1>Welcome to WeIntern</h1>
      </main>

      <Footer />
    </>
  );
}